# ViePN AI Keyboard

Ứng dụng iOS (SwiftUI) và bàn phím mở rộng (UIKit), hỗ trợ gõ tiếng Việt/tiếng Anh offline và trợ lý AI khi người dùng chủ động yêu cầu. iOS 16+.

## Các tính năng và cách sử dụng

| Nhóm | Tính năng | Vị trí |
| --- | --- | --- |
| Gõ tiếng Việt | Telex, VNI; song ngữ Việt–Anh; phím dấu lặp để hủy dấu | Ứng dụng → Bàn phím |
| Tốc độ | Xử lý phím ngay khi chạm, từ điển theo tiền tố, gợi ý tính ở nền | Bàn phím |
| Vùng chạm | Mở rộng vùng chạm sang nửa khe trống giữa hai phím, không đổi nội dung gõ tự động | Bàn phím → Gõ thông minh → Vùng chạm phím rộng hơn |
| Sửa lỗi | Gợi ý từ tiếng Anh khi lỡ nhấn phím kề bên; **không tự thay thế** | Thanh gợi ý |
| Nhận loại ô nhập | Ô email, URL, số, mật khẩu/mã OTP: gõ đúng ký tự, không biến Telex/VNI, không tự sửa, không gợi ý, không học từ; ô email/URL có hàng phím nhanh `@`, `.com`, `.vn`, `/`, `https://`; ô số tự mở bàn phím số | Tự động theo ô đang nhập |
| Vuốt song ngữ | Vuốt qua phím QWERTY để nhập từ tiếng Việt có dấu hoặc tiếng Anh; gợi ý các dấu khác nhau | Bàn phím → Gõ thông minh → Vuốt chữ |
| Vệt vuốt | Vệt sáng xanh cyan, quầng sáng và điểm sáng bám ngón tay, tự mờ khi nhấc tay | Bàn phím → Hiệu ứng vệt sáng khi vuốt |
| Hoàn tác | Backspace lùi theo phím Telex; sau khi chạm một gợi ý từ, nhấn giữ **AI → Hoàn tác sửa từ** | Bàn phím |
| AI viết lại | Nhấn giữ **AI → Viết lại · 3 phiên bản** để lấy 3 cách viết; chọn mẫu rồi chèn hoặc sao chép | Bàn phím, cần quyền và API |
| Giọng văn | Tự lưu tối đa 8 câu mẫu, có thể xóa; chỉ tham khảo giọng văn khi bạn chủ động dùng AI | Ứng dụng → Bàn phím → Phong cách viết cá nhân |
| Hồ sơ người nhận | Chọn thủ công hoặc nhận diện tên từ đoạn hội thoại bạn chủ động dán và cung cấp nhãn người gửi | Ứng dụng → AI / Bàn phím (giữ AI) |
| Dịch | Chọn ngôn ngữ đích trong cài đặt; nhấn giữ AI → Dịch nội dung | Ứng dụng → Bàn phím → Dịch sang |
| Giọng nói | Thu âm và nhận dạng trong **ứng dụng chính**; kiểm tra văn bản và dùng **Đưa sang bàn phím** | Ứng dụng → Trợ lý |
| Clipboard | Bấm Dán để nhập thủ công; nhấn giữ Dán để quản lý các đoạn tự lưu | Bàn phím / Ứng dụng |
| Mẫu gõ | Gõ `;date`, `;time`, `;ten` rồi nhấn dấu cách. Biến `{date}`, `{time}`, `{recipient}` | Ứng dụng → Bàn phím → Mẫu gõ nhanh |
| Keyboard Studio | Chủ đề, chiều cao và khoảng cách phím, rung, một tay, gợi ý, ngôn ngữ | Ứng dụng → Bàn phím |

Tính năng `{recipient}` **chỉ** chèn tên hồ sơ đã được người dùng chọn. Nếu chưa chọn, biến giữ nguyên để tránh đoán sai. Lệnh `;ten` được thêm một lần khi nâng cấp; người dùng có thể xóa hoặc sửa.

### Vuốt tiếng Việt có dấu

Bật **Vuốt chữ để nhập từ**, **Hiệu ứng vệt sáng khi vuốt** và **Tự phân biệt Việt – Anh**. Vuốt trên phím không dấu theo hình dạng từ, thả ngón tay để chèn từ và khoảng trắng:

- Vuốt `c-h-a-o` → đề xuất `chào`.
- Vuốt `t-o-i` → đề xuất `tôi`.
- Vuốt `t-h-u-o-n-g` → đề xuất `thương` hoặc `thường`.
- Vuốt `b-a-n` → có thể chọn `bạn`, `bàn`, `bán` trên thanh gợi ý.
- Vuốt `o-r` → `or` trong tiếng Anh.

Không thể biết dấu tiếng Việt chỉ từ tọa độ ngón tay trong mọi tình huống; từ điển offline và ưu tiên ngôn ngữ được dùng để xếp hạng. Nếu có nhiều từ trùng đường vuốt, **chạm phương án đúng trên thanh gợi ý trước khi tiếp tục gõ**. Chế độ **Chỉ tiếng Anh** không trả từ tiếng Việt có dấu; chế độ **Ưu tiên tiếng Việt** xếp từ tiếng Việt trước. Phải chuyển sang bàn phím khác rồi quay lại ViePN để tải lại thiết lập.

### Tự học lựa chọn dấu sau khi vuốt

Ví dụ: vuốt đường phím `m-i-n-h`. Bàn phím hiển thị thanh lựa chọn cuộn ngang gồm **minh, mình, mính, mĩnh, mỉnh, mịnh** (và các gợi ý khác nếu phù hợp). Bạn có thể chạm chọn đúng biến thể; bàn phím chỉ sửa đoạn từ vừa được tạo bởi lần vuốt và giữ khoảng trắng cuối từ.

- Ban đầu hiển thị đủ sáu kiểu dấu. Từ dự đoán theo từ điển có thể được điền trước nhưng bạn luôn có thể chọn phương án khác.
- Mỗi lần **chạm chọn** một phương án, hệ thống ghi nhận một lượt cho từ chính xác đó. Nếu tiếp tục gõ mà không đổi từ vừa vuốt, hệ thống tính từ đã được chấp nhận một lượt.
- Sau khi ghi nhận ít nhất 5 lần và một lựa chọn đạt ít nhất 3 lần, thanh gợi ý rút còn **những biến thể dùng thường xuyên** (tối đa 3). Nhấn **Tất cả ···** để xem lại mọi biến thể, kể cả những từ chưa từng chọn.
- Tần suất được lưu **trên thiết bị trong App Group**, chỉ là số lượt cho các từ, không lưu đường vuốt hay tọa độ. Bật/tắt ở **Bàn phím → Tự học từ tôi thường chọn khi vuốt**; có nút **Xóa lịch sử học từ vuốt**.
- Các biến thể được tạo theo dấu tiếng Việt, có thể gồm những cách viết rất ít dùng; bàn phím không mặc định khẳng định chúng đều là từ đúng trong mọi ngữ cảnh.

### Ví dụ Telex/song ngữ

- **Tự động**: `or` → `or`; `store` → `store`; `tooi` → `tôi`; `thuongw` → `thương`.
- **Ưu tiên tiếng Việt**: `or` → `ỏ`; thêm `r` lần nữa (`orr`) → `or`.
- Phím xóa lùi theo chuỗi phím đã gõ, kể cả khi một phím đã biến đổi nhiều ký tự.

## Hồ sơ kèm ảnh chụp làm mẫu nhận diện

- Mở **AI & API → Hồ sơ người nhận**, nhập tên, vai quan hệ và chọn **Kèm ảnh chụp màn hình Zalo / Messenger**. Ảnh cần có tiêu đề tên người đang trò chuyện. ViePN đọc tên bằng Apple Vision ngay trên iPhone và cho xem trước.
- Bấm **Thêm & chọn hồ sơ** để tạo hồ sơ gắn với mẫu, hoặc **Gắn ảnh cho hồ sơ đang chọn** để thêm mẫu vào hồ sơ đã có.
- Chỉ **vùng thanh tiêu đề** được lưu dưới dạng ảnh mẫu vào App Group có iOS Data Protection. Tin nhắn trong ảnh gốc không được lưu trong kho ảnh mẫu. Mỗi hồ sơ hiện lưu một mẫu; có thể thay ảnh khác.
- Khi người dùng **chủ động chọn một ảnh chụp cuộc trò chuyện mới** trong **Trợ lý**, OCR của ảnh mới được đối chiếu với tên thanh tiêu đề của các ảnh mẫu. Khi có khớp duy nhất và **Tự khớp tên** đang bật, hồ sơ được chuyển tự động; trùng tên thì yêu cầu chọn.
- Tên Zalo và tên tự đặt trong hồ sơ có thể khác nhau, vì phần so khớp dựa trên tên đã đọc trong ảnh mẫu.
- **Không thể nhận ảnh màn hình chỉ vì người dùng chuyển sang một cuộc chat khác trong Zalo**: iOS không cấp quyền đọc màn hình ứng dụng khác cho keyboard extension. Tính năng tự động chạy *sau khi ảnh được cung cấp*, không tự quan sát màn hình nền. Ảnh của người khác phải được chia sẻ có chủ đích và tuân thủ quyền riêng tư.

### Nếu ảnh chụp đầy đủ nhưng OCR vẫn không đọc được tên

Trong **AI & API → Hồ sơ người nhận**, chọn ảnh từ Thư viện. Bản mới sẽ:
1. Tự xoay ảnh về đúng hướng và chạy OCR trên toàn ảnh **lẫn một lần riêng ở 30% phía trên** để tìm tiêu đề chữ nhỏ.
2. Hiện ảnh xem trước vùng đầu ảnh và danh sách các dòng OCR tìm thấy. Chạm đúng dòng tên để dùng vùng chữ đó làm mẫu.
3. Nếu vẫn không đọc được, nhập **Tên hồ sơ**, kéo thanh **Vị trí từ mép trên** cho đến khi phần ảnh xem trước chứa đúng tên, rồi bấm **Dùng vùng ảnh này làm mẫu**. Xem kỹ vùng cắt trước khi lưu.
4. Chỉ **vùng ảnh cắt** được lưu sau khi xác nhận, không lưu cả ảnh chụp màn hình. Đừng chọn vùng có tin nhắn riêng tư. Không tự động đọc màn hình Zalo đang hoạt động.

## Sửa lỗi không nhận ra tên trong ảnh đầy đủ

- OCR tiêu đề nay hỗ trợ tên nằm **lệch trái/phải** hoặc **thấp hơn** trên các giao diện Zalo/Messenger khác nhau; không còn buộc tên ở giữa 23–77% chiều ngang.
- Apple Vision xét nhiều ứng viên OCR và ưu tiên tên hồ sơ bạn vừa nhập; có xử lý trường hợp `Tên · Đang hoạt động` hoặc `Tên Online` bị ghép thành một dòng.
- Ở **AI & API → Hồ sơ người nhận**, sau khi chọn ảnh, bạn có thể **sửa tên OCR đã đọc** trước khi gắn ảnh mẫu. Hãy xem vùng ảnh cắt có đúng tên không. Không lưu ảnh chứa nội dung trò chuyện khi bạn chưa kiểm tra.
- Ảnh không có tiêu đề nhìn thấy, OCR không đọc được chữ, hoặc ảnh quá mờ vẫn có thể không khớp. Khi đó dùng hồ sơ thủ công hoặc ảnh khác. OCR không thể tự nhìn màn hình Zalo đang mở; bạn phải chủ động chọn ảnh.

## Sửa lỗi mọi ảnh đều được gán cho một hồ sơ

Bản sửa chuyển từ cách lấy ảnh có điểm tương đồng cao nhất sang **so khớp tiêu đề đối chiếu đồng thời tất cả hồ sơ**:

- Không chọn hồ sơ đầu tiên chỉ vì mẫu ảnh có giao diện giống Zalo/Messenger. Chữ tên cụ thể trong vùng tiêu đề mới đủ điều kiện tự chọn hồ sơ.
- Khi OCR phát hiện nhiều tên khớp các hồ sơ khác nhau trong vùng tiêu đề, yêu cầu xác nhận thay vì chọn tên xuất hiện đầu tiên.
- Kết quả Vision Feature Print chỉ giúp sắp xếp tối đa 3 hồ sơ có thể phù hợp để **người dùng xác nhận thủ công**; không khẳng định danh tính hay tự chọn từ đặc trưng hình ảnh.
- Mỗi ảnh mới chọn trong **Trợ lý** làm trống hồ sơ cũ ngay trước khi nhận diện. Không lấy lịch sử của người trước nếu ảnh mới chưa được nhận diện.
- Bỏ các kết quả OCR cũ trả về chậm khi người dùng đã chọn một ảnh khác. Khi chọn đúng hồ sơ, lịch sử và lời gợi ý được làm mới theo người đó.

## AI nhận diện người nhận bằng ảnh mẫu đã lưu

**Đã triển khai trong ứng dụng ViePN chính → Trợ lý → Ảnh chụp hội thoại:**

- Tại **AI & API → Hồ sơ người nhận**, chọn hoặc tạo hồ sơ rồi **Kèm ảnh chụp màn hình**. Ứng dụng chỉ lưu ảnh cắt của tiêu đề sau khi bạn xác nhận, không lưu toàn ảnh chat.
- Khi bạn chủ động chọn một ảnh chat mới trong **Trợ lý**, iPhone quét chữ trên ảnh (Apple Vision OCR) và đối chiếu với tên hồ sơ **hoặc tên tiêu đề của ảnh mẫu đã lưu**, kể cả khi biệt danh Zalo khác tên trong danh bạ.
- Nếu OCR xác nhận chính xác tên tiêu đề **và** chỉ trùng một hồ sơ, tùy chọn **Tự khớp tên khi Dán hội thoại** cho phép tự áp dụng hồ sơ đó, dùng ngay ghi chú và lịch sử tương ứng trong phần AI soạn tin.
- Nếu OCR không đọc được tên, ViePN thử **đặc trưng hình ảnh** của vùng tiêu đề đã cắt bằng Vision Feature Print. Đặc trưng hình ảnh chỉ là chứng cứ tương đồng; không xác minh danh tính và **không tự đổi hồ sơ khi chỉ khớp bằng hình ảnh**. Người dùng phải xác nhận.
- Khi không có bằng chứng tin cậy hoặc có nhiều hồ sơ trùng tên, ứng dụng yêu cầu chọn thủ công, không suy đoán người nhận từ nội dung tin nhắn. Toàn bộ xử lý nhận diện ảnh nằm trên iPhone, không cần gửi ảnh tới Gemini/OpenAI.
- Sau khi xác nhận/tự chọn hồ sơ, người dùng có thể mở **Gợi ý trả lời** hoặc **Nhắn gì hôm nay?**; gọi AI tạo câu là thao tác riêng và tuân thủ chế độ đồng ý/ẩn thông tin nhạy cảm.

**Giới hạn iOS:** Không có API công khai để ViePN hoặc AI tự chụp màn hình, đọc tiêu đề Zalo/Messenger hoặc theo dõi thay đổi người nhận khi người dùng chỉ mở khung chat. Ảnh mới phải được người dùng **chọn hoặc chia sẻ có chủ đích**. Ảnh mẫu đã lưu không thể tự nhận diện trạng thái màn hình nếu không có ảnh đầu vào mới.

## Nhận diện người nhận từ ảnh chụp Zalo, Messenger

Trong **Trợ lý → Ảnh chụp hội thoại**, chọn một ảnh chụp do bạn chủ động cung cấp. ViePN dùng **Apple Vision OCR offline trên iPhone** và chỉ xét chữ ở vùng tiêu đề điều hướng phía trên màn hình để tìm tên người đang trò chuyện.

- Khi có **một hồ sơ trùng chính xác duy nhất** và bạn đã bật **Tự khớp tên khi Dán hội thoại** trong mục AI & API, ViePN tự chọn hồ sơ đó; nếu tắt tùy chọn, ứng dụng hiện nút **Chọn hồ sơ** để bạn xác nhận.
- Khi có **nhiều hồ sơ trùng tên**, hiện tất cả để người dùng chọn thủ công. Không chọn theo tên xuất hiện trong nội dung tin nhắn, tên không đầy đủ hoặc dự đoán mơ hồ.
- Nếu ảnh bị cắt mất tiêu đề hoặc ứng dụng có bố cục khác, ViePN không khẳng định nhận diện thành công; bạn có thể chọn hồ sơ thủ công ở mục AI & API.
- Sau khi xác nhận, bộ gõ sử dụng đúng cách xưng hô và lịch sử được lưu riêng cho hồ sơ đó. Có thể lưu tên hồ sơ trùng với tên hiển thị trên Zalo/Messenger để nhận diện dễ hơn.
- Ảnh và OCR **không được gửi tới nhà cung cấp AI chỉ để xác định tên**. Chức năng AI tạo câu trả lời vẫn có điều kiện đồng ý riêng.

**Giới hạn của iOS:** Bàn phím tùy chỉnh không được tự đọc tiêu đề, danh sách chat, tên người dùng hay màn hình của Zalo hoặc Messenger khi đang gõ. Do đó nhận diện tên hoàn toàn tự động không cần thao tác/chia sẻ là không được đảm bảo bằng API công khai. Không cần và không khuyến nghị inject, jailbreak hay trích xuất dữ liệu riêng của ứng dụng khác.

## Hội thoại cá nhân theo từng người

1. Trong ứng dụng chính, tạo hoặc chọn một **Hồ sơ người nhận** ở trang **AI & API**.
2. Mở **Trợ lý → Hội thoại riêng cho từng người**, dán đoạn chat bạn tự sao chép, có nhãn theo dòng:
   ```text
   Tôi: Hôm nay đi làm có mệt không?
   Bạn ấy: Hơi bận nhưng cũng ổn.
   Tôi: Vậy nhớ nghỉ ngơi nhé.
   ```
3. Kiểm tra nhãn người nói, xóa mật khẩu/số điện thoại/thông tin nhạy cảm rồi bấm **Lưu lịch sử**. Lưu tối đa 150 lượt cho mỗi hồ sơ, tổng cộng 1.000 lượt trên thiết bị; nhập trùng không tăng số lượt.
4. Bấm **Gợi ý trả lời** nếu lượt mới nhất là tin từ người kia; bấm **Nhắn gì hôm nay?** để nhận ba gợi ý chủ động bắt chuyện (không tự gửi).
5. Trên bàn phím ViePN, **nhấn giữ AI → Hôm nay nhắn gì? · Theo lịch sử**, xem ba gợi ý rồi chọn/chỉnh trước khi dùng.
6. Trong Trợ lý, có thể **tìm kiếm, sửa hoặc xóa riêng từng tin nhắn**; **Vì sao AI gợi ý?** hiển thị những đoạn hội thoại được chọn làm căn cứ. Có thể bật khóa giao diện bằng Face ID/mật mã.

ViePN không tự đọc hay theo dõi Zalo, Messenger hoặc bất kỳ ứng dụng khác. Lịch sử chỉ được lưu **khi bạn bấm Lưu**, tách theo hồ sơ đang chọn và có chức năng **Xóa toàn bộ lịch sử người này**. Khi bạn chủ động dùng AI online, ViePN chọn tối đa 6 lượt hội thoại có liên quan làm ngữ cảnh; nếu bật học văn phong, có thể kèm tối đa 5 câu do bạn tự đánh dấu Tôi và các ghi chú tự lưu. Lịch sử và ghi chú trên iOS được chuyển sang tệp App Group dùng iOS Data Protection; đây không phải mã hóa đầu-cuối và không bảo vệ khỏi ứng dụng đang chạy được cấp quyền. Không lưu bí mật hoặc cuộc trò chuyện quá nhạy cảm. Các tin nhắn đã lưu là dữ liệu tham chiếu cho AI trong lần suy luận, **không phải huấn luyện trọng số mô hình**. Ứng dụng không tự lên lịch gửi tin nhắn.

### Thanh ngữ cảnh trong khoảng trống bên dưới 5 nút công cụ

ViePN có một **vùng gợi ý cố định, không làm thay đổi vị trí hàng phím**:

- **Khi chưa gõ hoặc vừa kết thúc một từ:** hiển thị các emoji được sử dụng thường xuyên và các câu mở đầu hội thoại để bạn tùy ý chèn. Emoji được xếp hạng theo số lượt bạn **chủ động chọn** từ thanh này, không phân tích văn bản trong các ứng dụng khác.
- **Khi bắt đầu gõ:** chuyển ngay sang gợi ý từ theo tiền tố trong tiếng Việt–Anh; hiển thị từ đang gõ trước trong lúc kết quả tính toán offline đang được chuẩn bị.
- **Khi vuốt:** thay bằng các từ nhận diện được, các biến thể dấu tiếng Việt và nút **Tất cả** nếu lịch sử lựa chọn đã rút gọn danh sách.
- **Khi chèn khoảng trắng / xuống dòng để kết thúc từ:** tự quay lại emoji và các câu gợi chuyện.
- Có thể cuộn ngang qua các emoji, mẫu lời nhắn và gợi ý từ. Bấm một chip để chèn nội dung; bàn phím không tự gửi tin nhắn.
- Câu gợi chuyện ở trạng thái chờ là **mẫu offline** có thể dùng tên hồ sơ đã được bạn chọn, không phải câu do AI tự suy luận từ tin nhắn chưa được người dùng chia sẻ. AI lịch sử hội thoại vẫn chỉ chạy khi bạn chủ động yêu cầu.

## ViePN 3.0 — Conversation Brain, Today AI và học có kiểm soát

**Đã triển khai trong mã nguồn:**

- **Conversation Brain:** Tra cứu offline những tin nhắn do người dùng chủ động nhập, xếp hạng theo nội dung liên quan và mức độ mới. Chỉ chọn tối đa 6 đoạn có nguồn để gửi kèm khi người dùng gọi Gemini/OpenAI, không gửi nguyên cả lịch sử.
- **Today AI:** Gợi ý 3 câu mở đầu hôm nay theo hồ sơ và lịch sử, không đoán cảm xúc hay khẳng định các sự kiện chưa được nhắc đến.
- **Vì sao AI gợi ý?** Trong Trợ lý, sau khi tạo câu gợi ý, bấm nút xem các tin nhắn đã lưu được truy xuất làm ngữ cảnh. Đây là giải thích *nguồn tham khảo*, không phải tiết lộ quá trình suy nghĩ nội bộ của AI.
- **Phân tích chủ đề offline:** Nhận diện nhóm chủ đề như công việc, sức khỏe, học tập, gia đình; hiển thị số lượt tin nhắn được phân loại. Đây là phân loại theo từ khóa, không phải kết luận tâm lý.
- **Smart Context Bar:** Phần trống dưới 5 nút công cụ hiện emoji được chọn thường xuyên và gợi chuyện khi chờ. Nếu có lịch sử nhập thủ công cho hồ sơ đang chọn, câu hỏi thăm offline có thể dựa trên chủ đề đã nhắc. Bắt đầu gõ hoặc vuốt thì hiện gợi ý từ, không thay đổi vị trí hàng phím.
- **Học theo từng người:** Khi dùng AI online, tùy chọn học giọng văn từ các lượt được đánh dấu **Tôi**, không học từ tin nhắn người nhận. Có thể bấm **Học giọng văn** trên từng câu gợi ý do AI tạo và quản lý tối đa 8 ví dụ văn phong.
- **Follow-up:** Chạm **Tạo nhắc hỏi thăm từ hội thoại** để điền gợi ý vào biểu mẫu lịch. Người dùng kiểm tra và chọn giờ trước khi bấm thêm vào Lịch iPhone; không tự lập lịch hay nhắn.
- **Bảng thống kê học:** Xem số lần chọn từ vuốt, emoji đã chạm và số ví dụ văn phong; có nút xóa thống kê.
- **Bảo vệ dữ liệu:** Trên iOS, lịch sử và ghi chú được ghi vào tệp App Group với **iOS Data Protection (completeUntilFirstUserAuthentication)** và tự chuyển dữ liệu từ UserDefaults đời cũ. Có thể bật tùy chọn khóa giao diện xem lịch sử bằng **Face ID hoặc mật mã**. Đây không phải mã hóa đầu-cuối; sau lần mở khóa đầu tiên, ứng dụng và keyboard extension đã được cấp quyền App Group vẫn có thể truy cập tệp. Không nhập nội dung quá nhạy cảm và bảo vệ thiết bị bằng mật mã.
- **Tốc độ:** Bộ gõ Telex/song ngữ, vuốt, emoji và gợi ý chữ không kích hoạt AI online trên từng phím; nhận diện vuốt và gợi ý từ tính ngoài luồng chạm chính.

**Sử dụng:** tạo/chọn hồ sơ ở **AI & API** → vào **Trợ lý** → nhập lịch sử với nhãn **Tôi:** / **Bạn ấy:** → **Lưu lịch sử** → chọn **Gợi ý trả lời** hoặc **Nhắn gì hôm nay?**. Trước khi sử dụng AI online, bật đồng ý và kiểm tra lịch sử phù hợp. Để xem căn cứ, chạm **Vì sao AI đưa ra những gợi ý này?**. Chọn riêng một câu, sửa, rồi đưa sang bàn phím. Có thể xóa lịch sử từng hồ sơ bất cứ lúc nào.

**Giới hạn:** ViePN không thể tự động đọc hoặc đồng bộ hội thoại bên trong Zalo, Messenger, Facebook. Bộ nhớ là truy xuất dữ liệu và thống kê cục bộ, **không phải huấn luyện lại trọng số mô hình**. Chưa có đánh giá thực tế trên iPhone 12 Pro Max về tốc độ, pin hay hiệu quả gợi ý; cần cài bản IPA mới sau khi build hoàn tất để kiểm thử.

## Quyền riêng tư và giới hạn iOS

- Không tự đọc Zalo, Messenger, Facebook, danh bạ, email hoặc hội thoại ứng dụng khác. Thông tin người nhận phải do người dùng chọn hoặc tự cung cấp qua nội dung dán.
- Bàn phím bên thứ ba **không truy cập micro trực tiếp**. Ghi âm và nhận dạng giọng nói hoạt động trong ứng dụng ViePN chính.
- Tính năng gõ, Telex, vuốt, gợi ý và mẫu từ hoạt động offline. **AI online chỉ chạy khi người dùng nhấn tác vụ** và bật tùy chọn đồng ý dùng AI; lời nhắn có thể được gửi đến nhà cung cấp AI đã chọn.
- Ví dụ phong cách viết, các hồ sơ người nhận và API key có thể được lưu trong **App Group UserDefaults**, chưa mã hóa bằng Keychain. Không lưu bí mật, mật khẩu, OTP, dữ liệu nhạy cảm; không chia sẻ bản sao ứng dụng có chứa khóa.
- iOS có thể chuyển sang bàn phím hệ thống tại ô mật khẩu và các trường bảo mật. Quyền Full Access là cần thiết với thao tác clipboard/AI qua extension; thao tác gõ offline không cần.
- Vùng chạm mở rộng là cải tiến xác định theo khoảng cách phím, **không** phải hệ thống ML theo dõi tọa độ/chạm. Gợi ý lỗi phím bên cạnh chỉ đề xuất, không tự sửa.
- Chưa có số đo độ trễ trên iPhone thật hoặc bảo đảm hoạt động giống bàn phím hệ thống trong mọi ứng dụng.

## Xây dựng ứng dụng

Yêu cầu macOS, Xcode 16+, [XcodeGen](https://github.com/yonaskolb/XcodeGen), iOS 16+.

```bash
xcodegen generate
xcodebuild -project ViePNAIKeyboard.xcodeproj -scheme ViePNAIKeyboard \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

Sau khi cài, mở **Cài đặt iOS → Cài đặt chung → Bàn phím → Các bàn phím → Thêm bàn phím mới** và bật ViePN AI Keyboard. Khi cài IPA ký bằng chứng chỉ Ad Hoc, **cả ứng dụng chính lẫn keyboard extension** phải có provisioning profile tương ứng; App Group phải khớp.

## Hoàn thiện trải nghiệm và ổn định

- **Sao lưu hội thoại:** Trong **Trợ lý → Hội thoại riêng cho từng người**, bấm **Xuất hội thoại người này** để mở Share Sheet của iOS. Bản xuất là **văn bản thuần không mã hóa**, chỉ chia sẻ với nơi đáng tin cậy. Nội dung xuất có nhãn `Tôi:` / `Bạn ấy:` và có thể dán trở lại đúng ô nhập lịch sử để khôi phục; không mang theo thời gian gửi gốc.
- **Kiểm tra ghi dữ liệu:** Khi lưu lịch sử hoặc ghi chú, ViePN xác nhận nội dung tồn tại trong vùng lưu trữ trước khi báo thành công. Nếu không lưu được vì tệp được bảo vệ đang khóa hoặc App Group không khả dụng, nội dung nhập được giữ lại để bạn thử lại.
- **Xóa hồ sơ đồng bộ:** Khi xóa một hồ sơ người nhận ở **AI & API**, ViePN xóa cả lịch sử và ghi chú gắn với hồ sơ đó. Nếu vùng lưu trữ bị khóa hoặc xóa chưa thành công, ứng dụng giữ hồ sơ lại để bạn xử lý; chức năng xóa toàn bộ lịch sử riêng cũng yêu cầu xác nhận.
- **An toàn khi gửi AI:** Không đưa các ghi chú/lịch sử bị phát hiện chứa thông tin nhạy cảm vào OpenAI hoặc Gemini; cần chỉnh hoặc xóa trước khi dùng. Khi thay đổi hồ sơ trong lúc AI xử lý, kết quả của hồ sơ trước không được hiển thị.
- **Cập nhật hồ sơ:** Khi mở lại Trợ lý sau khi chọn người nhận khác, giao diện tải lại đúng ký ức và loại bỏ bản nháp gợi ý còn thuộc hồ sơ cũ. Kết quả AI đang chạy cũng được bỏ qua nếu người dùng đổi hồ sơ giữa chừng.
- **Vuốt mượt hơn:** Đường vuốt theo hình dạng từ điển tiếng Việt–Anh được tính sẵn và tái sử dụng để giảm công việc CPU khi nhận diện lần sau.
- **Giới hạn kiểm chứng:** Các tính năng cần được thử với IPA đã ký trên iPhone. CI thành công chỉ chứng minh các kiểm thử và biên dịch trên môi trường GitHub; không bảo đảm tốc độ, quyền chia sẻ hay cảm giác vuốt trên máy thật.

## Tối ưu gõ lâu, chống lag và tránh loạn chữ

- **Thanh gợi ý ít cấp phát:** Tái sử dụng các nút gợi ý thay vì hủy/tạo `UIButton` và constraint mỗi lần gõ. Hạn chế giật khi gõ liên tục.
- **Dự đoán riêng:** Gom các yêu cầu dự đoán trong một hàng đợi nền, chỉ tính sau khoảng nghỉ gõ ngắn; trả về kết quả cũ sẽ bị bỏ qua.
- **Không ghi từ điển lên ổ sau mỗi dấu cách:** Từ mới được gom lại và ghi theo đợt; khi bàn phím đóng sẽ lưu phần còn lại.
- **Bảo vệ con trỏ:** Trước khi xóa/sửa một tổ hợp Telex, bàn phím kiểm tra đoạn chữ thực tế trước con trỏ có khớp nội dung mình đang xử lý hay không. Nếu không, dùng xóa phím mặc định để tránh xóa nhầm.
- **Vuốt có ngưỡng:** Cú chạm trượt nhẹ trên phím không còn được coi là một từ vuốt; đồng thời giảm số lần hit-test phím, giới hạn số lần vẽ vệt sáng mỗi khung hình và dùng hàng đợi nền riêng cho vuốt.
- **Tình trạng xác minh:** CI kiểm thử biên dịch; cảm giác gõ lâu trên iPhone thực tế vẫn cần được kiểm tra vì UIKit, bàn phím host (Zalo/Messenger) và thiết bị có thể khác môi trường build.

## Bộ giao diện bàn phím 18 phong cách + hiệu ứng chạm phím

Trong **ViePN → Cá nhân hóa → Giao diện bàn phím**, chọn 1 trong 18 chủ đề:
**System, Midnight, Ocean, Rose, Lavender, Mint, Sunset, Graphite, Sakura, Forest, Sand, Aurora, AMOLED, Neon, Cyberpunk, Coffee, Ice, Gold**. Lưới hiển thị màu nền và phím mẫu A/S/D, có dấu chọn cho theme đang dùng.

**Hiệu ứng gõ phím:** `Không hiệu ứng` (mặc định), `Pop` (nhấn nhẹ), `Glow` (sáng phím), `Bounce` (nảy), `Flash` (chớp). Hiệu ứng áp dụng trên lớp Core Animation của phím hiện có, không tạo các view hay ràng buộc Auto Layout mới mỗi lần chạm. Hiệu ứng không thay đổi ký tự gõ, không ghi lại văn bản và không gọi mạng.

**Chống lag:** Khi bật **Chế độ siêu nhẹ**, ViePN tự tắt hiệu ứng cùng gợi ý, vuốt, vệt sáng, rung và tự học từ, trong khi vẫn duy trì bộ gõ Telex/VNI. Cài đặt **Giảm chuyển động** của iOS luôn được ưu tiên. Chuyển sang bàn phím khác rồi quay lại ViePN để áp dụng cài đặt giao diện/hiệu ứng mới. Trên thiết bị thật vẫn cần kiểm tra độ mượt trong Zalo/Messenger.

## GitHub Actions / IPA

Mỗi push lên `main` chạy kiểm thử Swift và build iOS qua workflow [iOS Build](.github/workflows/ios.yml). Vào Actions → run mới nhất → Artifacts để tải sản phẩm nếu job tạo artifact. Workflow có đường ký Ad Hoc thủ công theo môi trường và secrets `ios-signing`; IPA chưa ký không thể cài trực tiếp.

## Cấu hình AI

Ứng dụng hỗ trợ khóa Gemini hoặc OpenAI do người dùng nhập (Bring Your Own Key). Chọn model tương thích, bật đồng ý dùng AI và thử kết nối trong ứng dụng; chỉ sử dụng tác vụ online nếu đã có khóa hợp lệ. Nên đặt giới hạn chi tiêu và không công khai khóa trong GitHub/IPA.

Backend Python tham khảo ở `backend/` là tùy chọn, không bắt buộc đối với chế độ gọi trực tiếp. Nếu triển khai backend ra Internet, phải thêm xác thực, rate limit và HTTPS.

## ViePN – Core upgrade

- API Key: lưu bằng Keychain của App Group trên iOS; key cũ chỉ bị xóa sau khi chuyển thành công. IPA ký lại phải giữ entitlement App Group. Nếu không lưu được key, ứng dụng báo lỗi và không ghi key mới vào UserDefaults.
- Gemini: nhập `auto` để chọn model từ catalog của API Key, hoặc chọn ID thủ công. Catalog ưu tiên model text ổn định, giữ cache ngắn trong bộ nhớ.
- Gõ riêng tư: tắt gọi AI và tự học từ khi bật; không tự xóa lịch sử đã lưu. Các thao tác lưu thủ công vẫn do người dùng quyết định.
- AI: hủy khi gõ tiếp, rời bàn phím hoặc đổi hồ sơ; menu giữ AI có lệnh Hủy yêu cầu. Thay bản nháp chỉ thực hiện khi có vùng văn bản được chọn rõ ràng.
- Sáu theme mới: Titanium Black, Pure White, Cyber Neon, Rose Gold, Emerald Jade, Vietnam Heritage.
- Glide: chỉ mục đầu/cuối từ, giữ nguyên xử lý dấu; từ học giữ 300 mục có tần suất cao nhất.

Cần kiểm thử ký IPA, Keychain/App Group, thay văn bản, chuyển hồ sơ và hiệu năng trên iPhone thật trước khi phát hành rộng.

Backend tùy chọn: đặt `VIEPN_BACKEND_TOKEN` dài/ngẫu nhiên trên máy chủ và gửi `Authorization: Bearer <token>` cho /reply. Rate limit 30 request/phút trên mỗi tiến trình; triển khai nhiều worker cần rate limiter dùng chung ở reverse proxy. Không nhúng token máy chủ vào IPA phát hành công khai.

### Gợi ý từ kế tiếp và transport
- Sau khi nhấn Space, gợi ý tối đa 3 từ theo ngữ cảnh 1–2 từ trước đó (bảng cụm từ Việt/Anh offline tự xây dựng, chưa phải mô hình thống kê lớn). Chạm để chèn; kiểm tra document ID và ngữ cảnh trước khi chèn.
- Dùng AITransport chung, session ephemeral, giới hạn dữ liệu trả về, kiểm tra hủy. Thêm Privacy Manifest cho UserDefaults ở hai target; cần kiểm toán các API khác và khai báo thu thập dữ liệu trước App Store.

- Bảng màu dùng chung cho UIKit và SwiftUI, Keyboard Studio xem trước đủ các hàng phím theo khoảng cách/chiều cao đang chọn. Tone Studio hiển thị ví dụ offline theo giọng điệu và độ dài. Gợi ý AI đã hiển thị cũng được kiểm tra lại document ID và hồ sơ trước khi sao chép/chèn.

- Clipboard tự hết hạn sau 7 ngày (lọc khi truy cập), không lưu OTP/mật khẩu qua thao tác lưu trực tiếp; chế độ riêng tư cũng không lưu clipboard. Cài đặt bàn phím không nhạy cảm có thể xuất/nhập JSON trong Keyboard Studio, xác nhận trước khi ghi đè. Không đưa khóa API, hội thoại, hồ sơ, clipboard hay từ đã học vào bản sao lưu.

## Cấu trúc mã nguồn theo module

App: ContentView giữ state và navigation shell; các thư mục Navigation, Components, Couple, AI, KeyboardStudio, Profiles, Setup chứa các extension giao diện. Assistant tách riêng ảnh, giọng nói, soạn thảo, lịch sử, lịch hẹn và chẩn đoán.

Keyboard: KeyboardViewController giữ state và vòng đời; Layout, Input, Suggestions, Glide, AI, Clipboard chứa các extension theo trách nhiệm. Các hàm và stored state cần được dùng giữa file có phạm vi internal trong cùng target; không thêm public API.

Shared: Settings, Typing, Conversation, Privacy, Diagnostics chia riêng logic; các type/keys/entitlement và signature hiện có được giữ nguyên. XcodeGen tự phát hiện file Swift trong Sources; workflow kiểm thử swiftc đã cập nhật để include các module mới.

## ViePN Intelligence Studio
- Tab Công cụ và nút Công cụ trong keyboard: hội thoại, tình cảm, dịch, công việc, viết, emoji, prompt, clipboard, con trỏ và riêng tư.
- AI Studio hỗ trợ Gemini/OpenAI theo từng yêu cầu trong app; kết quả chỉ xuất hiện để xem trước. Screenshot Studio OCR offline và xác nhận thủ công từng người nói.
- Keyboard Designer: mã HEX, ảnh nền thu nhỏ trên máy, độ đục, bo góc, font, âm thanh; lưu App Group. Từ điển TXT giới hạn 500 từ, prompt cá nhân tối đa 20; Emoji & Symbol có tìm kiếm không dấu và yêu thích. Thứ tự toolbar giữ nguyên chức năng các nút.

- Hoàn tác/làm lại: chỉ chỉnh sửa do ViePN chèn, trong bộ nhớ phiên bàn phím, kiểm tra document ID và ngữ cảnh đầy đủ. Không thay lịch sử Undo của ứng dụng chủ.
- Share Extension: chọn văn bản trong app khác → Chia sẻ → ViePN · Bản nháp, xác nhận nội dung, rồi Công cụ → Bản nháp trong bàn phím. Không gọi mạng. Bản signed cần thêm provisioning profile cho `com.viepn.aikey.share` cùng App Group: secrets `IOS_PROFILE_SHARE_BASE64` và `IOS_SHARE_PROFILE_NAME` trong môi trường ios-signing. Unsigned IPA CI kiểm tra cả hai extension.

- Tìm emoji ngay trong menu bàn phím theo từ đang gõ hoặc văn bản được chọn; OCR hiển thị vị trí trái/phải/giữa như gợi ý bố cục, người dùng vẫn tự gắn nhãn. Phân tích offline có thể mở trực tiếp từ Công cụ → Offline.

## Premium UI
- Toolbar Premium mặc định: Dán, Couple (icon), ViePN AI, Mẫu, Công cụ; Offline nằm trong Hub. Compact dùng icon; Classic dùng icon trên chữ dưới. Tự giảm nhãn khi thiếu chỗ và cuộn ngang khi cần; không giảm độ rộng dưới 44 pt.
- Toolbar Studio: đổi chế độ, kéo thả hoặc mũi tên để sắp xếp, ghim nút, chỉnh độ cao và bo góc, xem trước cùng layout engine. Dán/AI/Công cụ không thể ẩn để giữ các menu thiết yếu. Cấu hình được sao lưu JSON và tương thích backup cũ.
- Chip emoji/gợi ý thu gọn và theo theme; Intelligence Hub phân nhóm giao tiếp, soạn thảo, tiện ích. Không thay đổi Bundle ID hoặc hai extension.

## Premium 2.0
- Công cụ → Premium 2.0: Command Palette tìm lệnh tiếng Việt không dấu, AI Mind Reader (phân tích khả năng, không đọc suy nghĩ), Emotion Control, Simulator giả định, 7 Personality, Message Guardian local/cloud. Chỉ gửi khi bấm lệnh, kết quả cần xem trước.
- Workflow & Macro: tối đa 4 bước AI tuần tự, có chi phí từng bước; macro hỗ trợ biến ngày/giờ/tên và biến riêng. Tạo trong app và chạy từ Hub. Kho cá nhân gồm Draft Vault và clipboard theo 3 danh mục (clipboard 7 ngày), không tự thu thập nội dung; giới hạn 30 mục/kho.
- Trải nghiệm Pro: Ghost Typing dùng mẫu cục bộ có tiền tố khớp, không tự chèn; vuốt dấu cách tùy chọn mở Command/xóa từ/con trỏ; vùng chạm thích ứng trong phiên và nửa khe phím, không lưu lịch sử phím. Bốn bảng màu mới, hiệu ứng wave/RGB trên phím, âm/rung. Smart Text Selection dùng đoạn do iOS cung cấp và di chuyển con trỏ, không có quyền bôi đen tùy ý.
- Máy tính hỗ trợ + - × ÷, ngoặc, số thập phân; không eval. Formatter và biến chạy offline. Không thay đổi Bundle ID, Share Extension hoặc toolbar.

## Personal Intelligence 3.0
- Công cụ → Personal Intelligence 3.0: Second Brain, Timeline, Address Book dùng hồ sơ cũ và dữ kiện tự nhập, không tự đọc chat. Bộ nhớ 3.0 lưu file App Group có Complete Data Protection, không lưu plaintext fallback trên iOS. Chọn tối đa 6 dữ kiện trong app hoặc 1 mục trong keyboard và xác nhận trước khi gửi AI. Xóa trong Studio. Không phải mã hóa đầu cuối.
- Tone Mixer 6 cường độ độc lập + preset; Arena gửi hai API theo yêu cầu và có bước kết hợp trong app; Debate, Coach, Document, Social, Tutor, Extractor dùng prompt chuyên biệt. Không cam kết AI hiểu chính xác ý định người khác.
- Mini Apps: OCR chọn ảnh xử lý tại máy, chỉnh bản OCR rồi chọn tác vụ; nhắc hẹn bằng local notification đã xác nhận (không phải Apple Reminders), ngày giờ rõ định dạng dd/MM/yyyy HH:mm hoặc nhập thủ công. QR Core Image offline, mật khẩu sinh từ SystemRandomNumberGenerator, sao chép localOnly 60 giây; đổi đơn vị offline, tỷ giá nhập tay, diff tối đa 240 từ/3000 ký tự, ghi chú trong kho bộ nhớ 3.0. Không tự gửi dữ liệu hoặc tự thực thi tác vụ.
- Theme Scheduler đổi theme theo giờ khi mở keyboard, kiểm tra mỗi phút lúc hiển thị. Holographic, Obsidian Gold, Zen, Aurora Live, hiệu ứng tôn trọng Reduce Motion và performance. Giữ toolbar, Bundle ID và Share Extension. API, giao diện, OCR và thông báo cần thử trên iPhone thực tế.

## Offline Edition 4.0
- Công cụ → Offline Edition 4.0: 12 Studio riêng, không thêm AI hoặc toolbar. 8 bố cục, custom 10/9/7 chữ Latin, hàng số tùy chọn, Hangul Dubeolsik, Kana/Cyrillic ký tự trực tiếp và ký tự phụ trong Hub. Không có Kanji IME; Multi-Tap tắt Glide khi bật. Trackpad theo ký tự/từ/tăng tốc; Time Machine chỉ 30 chỉnh sửa được kiểm chứng trong phiên, không phục hồi lịch sử app khác.
- Visual Engine: vật liệu phím, hạt sáng/trái tim/cánh hoa, RGB lan sang phím cạnh, gradient nền chuyển động, giới hạn layer và tắt chuyển động trong performance/Reduce Motion. Sound nhập tệp audio tối đa 2 MB/3 giây, tùy khả năng thiết bị; Haptic cường độ. Theme Workshop JSON màu/vật liệu/hiệu ứng, không kèm ảnh/âm thanh.
- Text Expander, profiles, font Unicode, 12 tiện ích productivity, luyện gõ và thống kê tổng hợp opt-in, piano tổng hợp từng nốt, pixel art 12x12 và sticker ảnh có chữ, emoji favorites. Ảnh, piano, import/export và challenge chạy trong app; không tự gửi ảnh, không thu thập nội dung host. Không đổi Bundle ID/Share Extension. Cần thử thực tế trên iPhone.

## Typing Engine 5.0 — personalized continuation
- Telex và VNI dùng chung quy tắc nguyên âm và đặt dấu. Từ điển mở rộng bằng danh sách biên soạn, không phải corpus thống kê. Glide ưu tiên ngữ cảnh cá nhân chỉ trong các từ đã qua nhận diện đường vuốt.
- Bật tùy chọn tự học hiện có để học chuỗi 2–9 tiếng do chính ViePN nhập; ưu tiên cụm lặp ít nhất 2 lần, ngữ cảnh dài, tần suất và độ gần đây. Ví dụ sau khi học 'em ăn gì chưa nè', gõ 'em ăn' có thể thấy 'gì chưa nè'. Học khi chốt từ bằng dấu cách/dấu câu/return, khi đóng bàn phím nếu còn ngữ cảnh, hoặc khi host xóa trường văn bản sau khi từ cuối đã được xác nhận trong RAM. iOS không cung cấp sự kiện gửi chung cho mọi app.
- Kho giới hạn 1.000 n-gram, hết hạn sau 90 ngày không gặp lại, App Group file protection, không gửi mạng; ngừng học/gợi ý cá nhân trong chế độ riêng tư, có nút xóa. Không thu thập toàn bộ raw keystrokes; bộ lọc bí mật không tuyệt đối.
- Giữ nguyên các Studio và tính năng trước, Bundle ID, Share Extension và thiết lập ký. Tab Chủ sở hữu navy/champagne giữ liên hệ và tuyên bố quyền, thêm phiên bản/build và liên kết mã nguồn.

## Typing Premium 6.0
- Optional settings at Bàn phím → Typing Premium 6.0. Old features and toolbar stay unchanged. New input toggles default off. Personal phrase model v1 is backward compatible; adds coarse 6-hour count buckets and configurable minimum repetition (default 2). Explicit accepted/rejected correction pairs and short abbreviation expansions are bounded; no automatic rewrite from these pairs.
- Offline accent recovery is a bounded dictionary/phrase heuristic (not a trained language model). Smart punctuation and numeric grouping are explicit Hub actions. Pairing, double space, Shift, key popup, drag delete, delete repeat, and space-up continuation are opt-in. Continuous swipe is experimental exact normalized trace matching for known phrases, not a general multiword decoder. Touch calibration is an explicit 8-tap exercise; no passive coordinate log. Custom key actions extend existing Multi-Tap hold menu. English protection handles technical token contexts without overriding explicit language modes.
- Dictionary imports TXT/CSV first column/JSON array, merges up to existing 500-word cap, exports JSON. Dashboard counts explicit corrections/undo and existing aggregate analytics; no fabricated accuracy. New feedback clears with learning reset. All tools local; protected phrase file retained. Device tests are still required for keyboard gestures and UI.

## Typing Premium 7.0 Everyday Experience
- Bàn phím → Typing Premium 7.0: gợi ý chữ mờ trong candidate bar (không chèn vào host trước xác nhận), vuốt mở rộng, bộ quy tắc chính tả chọn thủ công, vùng miền và viết tắt, cách đặt dấu oa/oe/uy, tránh lặp khoảng trắng. Giữ nguyên tất cả lựa chọn cũ và toolbar. Không có AI mới.
- Cụm từ cá nhân: tìm kiếm, thêm/sửa/xóa/ghim, hiển thị số lần và ngày cuối. Ghim không hết hạn, kho n-gram v1 vẫn đọc được. Lưu file có bảo vệ, revision mới vô hiệu hóa ghi cũ; nếu khóa/bảo vệ file cản trở, sửa/nhập sẽ báo lỗi. Sao lưu mã hóa AES-256-GCM dùng khóa 256-bit Base64 do người dùng giữ, gộp cụm/từ/từ điển/Glide/cặp sửa theo giới hạn cũ, không gồm API key/clipboard. Không thể khôi phục nếu mất khóa.
- Bố cục một tay và ngang: tỷ lệ, chiều cao và khe từng hàng, tùy chọn yên lặng không ghi đè âm/rung cũ. Smart Paste ở menu nhấn giữ Dán và Hub, không thay nút Dán cũ. Precision Text Selection là xem/sao chép phạm vi trước con trỏ và di chuyển; iOS không cung cấp API đặt selection range tùy ý.
- Heatmap opt-in 10x5 chỉ vị trí chạm bắt đầu trên phím chữ, không ghi chuỗi phím. Diagnostics đọc số liệu độ trễ cũ và số liệu MetricKit app opt-in; báo cáo OS trễ, không thu stack trace, không xác nhận crash extension. Kiểm thử CLI thêm migration, pin, spelling, accent, heatmap, AES-GCM; UI smoke mở tab và Everyday phrase list. Cần kiểm thử cử chỉ thật trên iPhone.

### Vietnamese AutoCorrect Pro
New separate settings under Bàn phím → Typing Premium 7.0 → Gợi ý & chính tả. Default careful with accent recovery, off/suggest/advanced available. Contextual word corrections at keyboard-owned space/punctuation/return boundaries (not arbitrary host text or send buttons). Exact document/context checks, snippets and custom words protected; immediate backspace restores the original and removes the delimiter. Ambiguous words are suggestions; English/private modes bypass automatic rewriting. Local curated phrase rules plus feedback, not a comprehensive sentence language model. No changes to existing settings keys or app identifiers.

### Unified Typing Premium center
Bàn phím → Typing Premium now replaces the two 6.0 and 7.0 entry cards with one categorized navigation center: language/autocorrect, gestures, geometry, calibration, phrases, dictionary, encrypted learning backup, sentence accent recovery, analytics and diagnostics. Keyboard Hub → Typing Premium contains both existing tool menus. Existing settings keys, personal learning formats and feature implementations remain unchanged. UI smoke tests navigate the combined center and representative screens from both releases.

### Couple Studio · Midnight Rose
Unified host studio for conversation/OCR (speaker review), emotion presets, profile/DNA aggregate learning on explicit save, conflict/guardian, existing favorites, local writing templates, simulation, protected private journal and yearly local reminders. 32 styles; existing Couple settings, online providers and toolbar are preserved. Offline is a bounded keyword/template engine, not sentiment certainty or a general generative model. Cloud replies use existing consent and provider. No automatic sending. Journal and moments remain host-local, excluded from backups. UI smoke opens the new conversation screen.

### Couple conversation controls
Select an incoming turn, choose a reply goal, adjust per-request emotion and generate alternate offline templates. Cloud requests use explicit typed options and omit saved notes/history by default; the existing recipient role is still respected. Original Couple preferences are retained.

### Couple Signature
Integrated under existing Couple Studio: conversation Signature lab (spectrum, layer, literal/possible meanings, review, hypothetical branches, comparison, offline/AI humanize), explicit follow-up, profile aggregate language habits and reusable presets, writing modes, and a private searchable memory vault and timeline in Kỷ niệm. Quick Mode is in the existing Couple Hub menu; explicit selected text or clipboard input, offline preview, no toolbar change or auto-send. The vault stays in host application storage with complete file protection and is excluded from backup. Signature keeps only bounded aggregate statistics, not raw messages. Cloud calls require explicit confirmation; saved history and notes remain opt-in. Offline templates and qualitative review are limited and are not actual predictions of another person's feelings or actions.

### ViePN Tool Studio
The existing keyboard Tools button opens a functional catalog grouped by use instead of version. All 40 existing tools remain; Smart Text Editor and Clipboard Studio add guarded previews, explicit copy/replace/insert and local saved clipboard access. Search matches accent-insensitive titles and aliases; workspace pins are configured under Bàn phím → Typing Premium → Workspace & ghim công cụ. Contextual recommendations stay inside the hub, not on the toolbar. Learned phrase suggestions optionally match unaccented partial words in exact learned context; acceptance is explicit and revision-guarded. Clipboard access is explicit and requires Full Access where applicable. iOS may expose only a limited host text context; no whole-document claims.


## ViePN Core Edition

- 8 nhóm công cụ chính trên bàn phím; giữ toàn bộ 42 tên công cụ cũ trong Tất cả công cụ, tìm kiếm và ghim theo workspace.
- Toolbar mặc định Dán · Couple · ViePN AI · Dịch · Công cụ; nút Offline và Mẫu vẫn có thể ghim. Ghim tùy chỉnh cũ không bị ghi đè.
- Dịch mở trực tiếp menu ngôn ngữ với các tùy chọn tự nhiên, song ngữ và trang trọng; dùng luồng xử lý hiện có.
- Ứng dụng mở vào tab Bàn phím; Công cụ nâng cao thu gọn mặc định. Tab Sở hữu và các route cũ được giữ lại.
- Không thay đổi Bundle ID, extension, App Group, API key, dữ liệu học hoặc xử lý quyền riêng tư. Đây là bước hợp nhất lối truy cập, chưa xóa mã các engine trùng lặp.

### Chính tả tiếng Việt theo ngữ cảnh (Core Edition)
Tự sửa tại dấu cách/dấu câu/Enter với 107 mẫu sửa từ theo ngữ cảnh và 50 cụm sửa lỗi hai từ được kiểm thử. Ví dụ: không giám → không dám, chia sẽ → chia sẻ, bổ xung → bổ sung, sử lý → xử lý, trân thành → chân thành. Nếu gõ tiếp sát sau khi giám đã được sửa thành dám, phục hồi giám sát khi cả hai từ thuộc cùng phiên gõ và ngữ cảnh khớp. Không sửa từ đứng riêng chỉ vì có một từ gần giống, giữ từ điển cá nhân, chế độ English, riêng tư và nút xóa hoàn tác. Không gọi AI hoặc API. Tính năng chốt ở ranh giới từ, không can thiệp vào các phím Telex đang nhập.

### Vietnamese Intelligence Engine 2.0
Mô hình n-gram offline nhỏ, khởi tạo từ 150 câu mẫu chọn lọc và corpus hiện có; lập chỉ mục ngữ cảnh 1–4 từ, gợi ý phần tiếp nối tối đa 5 từ. Thêm 73 mẫu lỗi nhập liệu và phát hiện lỗi đơn (phím gần, đảo ký tự, thêm/bớt ký tự) có bằng chứng n-gram. Chỉ tự sửa khi đủ tin cậy. Đánh giá lại tối đa 5 từ do keyboard xác minh tự nhập, phục hồi cụm từ bằng mẫu ngữ cảnh; không sửa văn bản cũ ngoài phiên. Tiếp tục dùng dữ liệu n-gram cá nhân và phản hồi từ chối/đồng ý, không gửi dữ liệu lên mạng. Không phải mô hình thần kinh hoặc corpus tiếng Việt quy mô lớn; chưa đo chất lượng trên tập văn bản độc lập hoặc thiết bị thật.

Bản 2.0 tích hợp gợi ý n-gram cả lúc gõ dở và sau dấu cách; luôn ưu tiên cụm đã học của người dùng. Trọng số phím nhầm được rút ra từ các cặp sửa đã xác nhận nhiều lần, giới hạn ảnh hưởng và không tự sửa nếu ngữ cảnh yếu. Không lưu dữ liệu tọa độ phím mới; vùng chạm và hiệu chỉnh phím hiện có vẫn giữ nguyên.
