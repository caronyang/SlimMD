using System.Drawing;
using Windows.Data.Pdf;
using Windows.Storage;
using Windows.Storage.Streams;

// Reports how much ink each page of a PDF has, so blank / nearly blank pages
// (a print-CSS artefact, e.g. a diagram taller than the page) are detected
// objectively instead of by eyeballing.
//
// usage: pdfcheck <file.pdf> [dpi]
// exit code: 0 = no blank pages, 1 = at least one blank page, 2 = bad usage
if (args.Length < 1)
{
    Console.WriteLine("usage: pdfcheck <file.pdf> [dpi]");
    return 2;
}

var path = Path.GetFullPath(args[0]);
var dpi = args.Length > 1 ? int.Parse(args[1]) : 96;

var file = await StorageFile.GetFileFromPathAsync(path);
var pdf = await PdfDocument.LoadFromFileAsync(file);
Console.WriteLine($"pages={pdf.PageCount}  file={Path.GetFileName(path)}");

var blank = 0;
for (uint i = 0; i < pdf.PageCount; i++)
{
    using var page = pdf.GetPage(i);
    using var stream = new InMemoryRandomAccessStream();
    var options = new PdfPageRenderOptions
    {
        DestinationWidth = (uint)(page.Size.Width * dpi / 96.0),
        DestinationHeight = (uint)(page.Size.Height * dpi / 96.0),
    };
    await page.RenderToStreamAsync(stream, options);

    stream.Seek(0);
    using var net = stream.AsStreamForRead();
    using var buffer = new MemoryStream();
    net.CopyTo(buffer);
    buffer.Position = 0;
    using var bmp = new Bitmap(buffer);

    // Sample the page and count pixels that are clearly not white.
    var ink = 0L;
    var total = 0L;
    for (var y = 0; y < bmp.Height; y += 3)
    {
        for (var x = 0; x < bmp.Width; x += 3)
        {
            var c = bmp.GetPixel(x, y);
            total++;
            if (c.R < 245 || c.G < 245 || c.B < 245) ink++;
        }
    }

    var ratio = total == 0 ? 0 : (double)ink / total;
    var flag = ratio < 0.0008 ? "  <-- BLANK" : "";
    if (ratio < 0.0008) blank++;
    Console.WriteLine($"page {i + 1}: ink={ratio:P3}{flag}");
}

Console.WriteLine(blank == 0 ? "RESULT: no blank pages" : $"RESULT: {blank} blank page(s)");
return blank == 0 ? 0 : 1;
