# 📅 Các Thuộc Tính của ThingTimelineView

Các thuộc tính của **ThingTimelineView** được sử dụng để tùy chỉnh giao
diện, hiển thị dữ liệu thời gian và quản lý tương tác người dùng.

------------------------------------------------------------------------

## 🎨 Thuộc tính Cấu hình Giao diện và Đơn vị Thời gian

-   **spacePerUnit** (`CGFloat`) --- Khoảng cách giữa hai vạch dài (long
    tick mark).
-   **unitMode** (`ThingTimelineUnitMode`) --- Số giây giữa hai vạch
    dài.
-   **timeHeaderHeight** (`CGFloat`) --- Chiều cao thanh hiển thị thời
    gian phía trên.
-   **timeTextTop** (`CGFloat`) --- Khoảng cách từ trên cùng đến thanh
    thời gian.
-   **showTimeText** (`BOOL`) --- Bật/tắt hiển thị chuỗi thời gian.
-   **showShortMark** (`BOOL`) --- Bật/tắt hiển thị các vạch ngắn.

------------------------------------------------------------------------

## 🎨 Thuộc tính Màu sắc và Kiểu dáng

-   **tickMarkColor** (`UIColor *`) --- Màu của các vạch chia thời gian.
-   **backgroundGradientColors** (`NSArray *`) --- Danh sách màu
    gradient nền.
-   **backgroundGradientLocations** (`NSArray *`) --- Vị trí gradient
    nền.
-   **contentColor** (`UIColor *`) --- Màu nội dung lát cắt thời gian.
-   **contentGradientColors** (`NSArray *`) --- Gradient nội dung.
-   **contentAovGradientColors** (`NSArray *`) --- Gradient nội dung
    AOV.
-   **contentGradientLocations** (`NSArray *`) --- Vị trí gradient nội
    dung.
-   **eventGradientColors** (`NSArray *`) --- Gradient sự kiện.
-   **timeStringAttributes** (`NSDictionary *`) --- Thuộc tính văn bản
    cho chuỗi thời gian.
-   **midLineColor** (`UIColor *`) --- Màu đường chọn trung tâm.
-   **aiEventContentGradientColors** (`NSArray *`) --- Gradient nội dung
    sự kiện AI.

------------------------------------------------------------------------

## 🗂 Thuộc tính Dữ liệu và Trạng thái Hiện tại

-   **currentTime** (`NSTimeInterval`) --- Thời gian đang được chọn.
-   **date** (`NSDate *`) --- Ngày timeline hiển thị.
-   **timeZone** (`NSTimeZone *`) --- Múi giờ.
-   **isDragging** (`BOOL`, read-only) --- Có đang kéo timeline hay
    không.
-   **isDecelerating** (`BOOL`, read-only) --- Có đang trượt tiếp sau
    khi thả hay không.
-   **sourceModels** (`NSArray<id<ThingTimelineViewSource>> *`) ---
    Nguồn dữ liệu lát cắt.
-   **AIDetectionSourceModels**
    (`NSArray<id<ThingTimelineViewSource>> *`) --- Dữ liệu phát hiện AI.
-   **delegate** (`id<ThingTimelineViewDelegate>`, weak) --- Nhận sự
    kiện từ timeline.

------------------------------------------------------------------------

## 🔲 Thuộc tính Chế độ Chọn (Selection Mode)

-   **selectionBoxColor** (`UIColor *`) --- Màu hộp chọn.
-   **selectedTimeRange** (`NSRange`, read-only) --- Phạm vi thời gian
    đã chọn.
-   **isSelectionEnabled** (`BOOL`, read-only) --- Chế độ chọn đang bật
    hay không.
-   **selectionTimeBackgroundColor** (`UIColor *`) --- Màu nền thời gian
    được chọn.
-   **selectionTimeTextColor** (`UIColor *`) --- Màu chữ thời gian được
    chọn.
-   **selectionTimeTextFontSize** (`NSUInteger`) --- Kích thước font
    thời gian chọn.
