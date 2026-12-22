# SpeedRun Ethereum 5 · oracles

[Đề bài](https://speedrunethereum.com/challenge/oracles) · [Mẫu gốc](https://github.com/scaffold-eth/se-2-challenges/tree/challenge-oracles)

Mở cả /whitelist, /staking và /optimistic. Trong thư mục bài, chạy một mô phỏng local bằng yarn simulate:whitelist, yarn simulate:staking hoặc yarn simulate:optimistic. Các API mô phỏng bị tắt trong production.

Hợp đồng chính là `OptimisticOracle` trong `packages/hardhat/contracts`. Mã giao diện ở `packages/nextjs`. Lời giải có sự hỗ trợ của AI, chỉ dùng cho học tập trên mạng thử nghiệm.

## Chạy local

Dùng Node.js 24 LTS, Git và Yarn 4. Chạy `yarn install`, sau đó `yarn test`. Nếu chưa có Yarn, thay từ `yarn` đầu lệnh bằng `node .yarn/releases/yarn-4.18.1.cjs`.

1. Mở terminal chạy `yarn chain`.
2. Khi mạng local đã khởi động, chạy `yarn deploy --network default` từ terminal khác.
3. Chạy `yarn start` và mở [/optimistic](http://localhost:3000/optimistic).

Chạy `yarn next:check-types` để kiểm tra TypeScript, `yarn next:build` để build và `yarn lint` để kiểm tra quy tắc mã nguồn. Bộ test hợp đồng đã chạy trên local gồm 81 ca. Chưa nộp bài trên website.

## Sepolia

Dùng ví test riêng. Chạy `yarn generate` rồi `yarn account`, nhận ETH thử nghiệm và thêm ETHERSCAN_API_KEY vào `packages/hardhat/.env`. Chạy `yarn deploy --network sepolia` rồi `yarn verify --network sepolia`. Kiểm tra ABI và địa chỉ của chain 11155111 trong `packages/nextjs/contracts/deployedContracts.ts`. Đặt `NEXT_PUBLIC_CHAIN=sepolia` khi build giao diện công khai. Không commit .env hoặc khóa riêng.

Xem thêm tài liệu khung ở SCAFFOLD-ETH.md. Giữ các tệp giấy phép khi chia sẻ.
