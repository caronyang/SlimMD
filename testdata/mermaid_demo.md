# Mermaid 測試

```mermaid
sequenceDiagram
    autonumber
    participant DVR
    participant Server
    DVR->>Server: 建立 HTTPS 連線並提出 MAC 驗證請求
    Server->>Server: 檢查 MAC 是否已授權且完成車輛配對
    alt MAC 未授權或未配對
        Server-->>DVR: 驗證失敗，拒絕連線
    else MAC 驗證通過
        Server-->>DVR: 簽發連線 Token（效期 10 小時）
    end
```

```mermaid
flowchart LR
    A[開始] --> B{檢查}
    B -->|通過| C[完成]
    B -->|失敗| D[重試]
```

```js
// 一般程式碼區塊仍應正常顯示
console.log("hello");
```
