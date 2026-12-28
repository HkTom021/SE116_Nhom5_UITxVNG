-- SQL SERVER | KHUNG TỰ LUYỆN 10 TRANG
-- Tìm TRANG 01 đến TRANG 10. Từng khung độc lập và được đặt trong chú thích.
-- Chép phần giữa /* và */ sang cửa sổ mới, điền <...> rồi chạy riêng.
-- Hai ví dụ trang 09 dùng tên cột trong QLRESORT. Kết nối đúng cơ sở dữ liệu trước khi chạy.

-- ====================================================================
-- TRANG 01 | Tạo bảng và khai báo khóa | CÂU 1   /   3 ĐIỂM
-- An đặt hai đơn D1 và D2. MaHK của An được lặp ở bảng đơn. MaDon phải riêng cho từng đơn. Hãy tìm cột xác định một dòng trước khi gõ lệnh.
-- Tạo bảng cha trước, bảng con sau   KHUNG TỰ ĐIỀN
/*
create database <TenCSDL>
go
use <TenCSDL>
go
create table <BangCha> (
    <MaCha> char(5) primary key,
    <Ten> varchar(50)
)
create table <BangCon> (
    <MaCon> char(5) primary key,
    <MaCha> char(5) references <BangCha>(<MaCha>),
    <Ngay> smalldatetime
)
*/

-- Thay <...> và kiểu dữ liệu theo đề. Tại một cột, references đã đủ để khai báo khóa ngoại. Cột bắt buộc thì thêm not null trước references.
-- Ba cột cùng xác định một dòng   RESORT   /   CTDICHVU
/*
create table CTDICHVU (
    MaDatPhong char(5) references DATPHONG(MaDatPhong),
    MaDV char(5) references DICHVU(MaDV),
    NgaySuDung smalldatetime,
    SoLuong int,
    ThanhTien money,
    primary key (MaDatPhong, MaDV, NgaySuDung)
)
*/

-- Thêm khóa còn thiếu hoặc tham chiếu hai lần   CHỌN THEO ĐỀ
/*
alter table <Bang> add constraint <TenPK> primary key (<A>, <B>)
alter table <Con> add constraint <TenFK>
foreign key (<CotCon>) references <Cha>(<CotCha>)
*/

-- Đề vé xe có cả MaTramDi và MaTramDen. Mỗi cột khai báo references TRAMDUNG(MaTram) riêng. Khi đọc tên hai trạm, nối TRAMDUNG hai lần với hai bí danh.
-- Dễ sai   Khóa chính ghép chỉ viết một lần ở cuối bảng. Khóa ngoại ghép viết foreign key (A,B) references Cha(A,B) đúng thứ tự. Không tạo lại khóa đã khai báo ở cột.

-- ====================================================================
-- TRANG 02 | Chọn biểu thức cho CHECK | CÂU 2.1–2.2   /   1 ĐIỂM
-- Quầy lễ tân nhập phòng Deluxe giá 500.000 đồng. Đề yêu cầu “lớn hơn 500.000” nên đúng 500.000 vẫn bị từ chối. Quy tắc này chỉ áp dụng cho Deluxe.
-- Kiểm tra dữ liệu trên cùng một dòng   MỖI QUY TẮC MỘT TÊN
/*
alter table <Bang> add constraint <TenRangBuoc>
check (<DieuKienDung>)
*/

-- Dấu hiệu trong đề | Điều kiện đặt trong check
-- Dương / không âm | <Cot> > 0    /    <Cot> >= 0
-- Từ A đến B, nhận cả hai mốc | <Cot> between <A> and <B>
-- Chỉ nhận một trong ba giá trị | <Cot> in ('<A>', '<B>', '<C>')
-- Hai trạm khác nhau | MaTramDi <> MaTramDen
-- Ngày trả không trước ngày nhận | NgayCheckOut >= NgayCheckIn
-- Nếu A thì B | not (<A>) or (<B>)
-- Nếu là Deluxe thì phải vượt giá sàn   RESORT   /   2.1
/*
alter table PHONG add constraint CK_GiaDeluxe
check (LoaiPhong <> 'Deluxe'
       or (GiaPhong is not null and GiaPhong > 500000))
*/

-- Suite giá 400.000 thỏa vế trái. Deluxe giá 600.000 thỏa vế phải. Deluxe giá 500.000 bị chặn vì cả hai vế đều sai.
-- Chuỗi và số điện thoại   LIKE   /   NOT LIKE
-- Cần kiểm tra | Mẫu điều kiện
-- Bắt đầu bằng 0 | SoDT like '0%'
-- Kết thúc bằng VN / có ký tự @ | Ma like '%VN'    /    Email like '%@%'
-- Ký tự thứ hai là A | Ma like '_A%'
-- Không rỗng và chỉ gồm chữ số | SoDT <> '' and SoDT not like '%[^0-9]%'
-- Đúng 10 chữ số khi đề yêu cầu | SoDT like replicate('[0-9]', 10)
-- Dấu % khớp từ 0 ký tự trở lên, _ khớp đúng một ký tự. [^0-9] tìm một ký tự ngoài khoảng 0–9. not like phủ định cả mẫu nên loại được 09A.
-- Dễ sai   CHECK có thể cho qua null. Dùng not null nếu bắt buộc nhập. Resort 2.2 chỉ yêu cầu đầu số 0. Đừng tự thêm điều kiện 10 chữ số vào bài đó.

-- ====================================================================
-- TRANG 03 | Trigger kiểm tra hoặc cập nhật | CÂU 2.3   /   1 ĐIỂM
-- Đọc động từ của đề. “Báo lỗi và hủy” thì tìm dòng vi phạm. “Cập nhật tổng” thì tìm các mã vừa bị tác động và tính lại từ bảng chi tiết.
-- Chặn thao tác nếu có ít nhất một dòng sai   THÊM VÀ SỬA
/*
go
create trigger <TenTrigger> on <BangChiTiet>
after insert, update
as
begin
    set nocount on
    if exists (
        select 1 from inserted i join <BangCha> p on p.<Ma> = i.<Ma>
        where <DieuKienViPham>
    )
    begin
        raiserror(N'Dữ liệu không hợp lệ', 16, 1)
        rollback transaction
        return
    end
end
go
*/

-- Resort nối CTDICHVU với DATPHONG qua MaDatPhong. Lọc i.NgaySuDung not between p.NgayCheckIn and p.NgayCheckOut. Giữ cả giờ phút.
-- Tính lại tổng sau khi thay đổi chi tiết   THÊM, SỬA VÀ XÓA
/*
go
create trigger <TenTrigger> on <ChiTiet>
after insert, update, delete
as
begin
    set nocount on
    update p
    set <CotTong> = isnull((
        select sum(d.<Tien>) from <ChiTiet> d
        where d.<Ma> = p.<Ma>
    ), 0)
    from <BangCha> p
    where p.<Ma> in (select <Ma> from inserted
                     union select <Ma> from deleted)
end
go
*/

-- Dễ sai   inserted là dòng mới, deleted là dòng cũ. Nếu đề chỉ yêu cầu thêm, giữ insert và nhánh inserted. Một lệnh có thể thêm nhiều dòng. Nếu đề vé xe kiểm tra lúc thêm đơn, cần kiểm tra thêm khi ghi chi tiết.

-- ====================================================================
-- TRANG 04 | Nối bảng và lọc thời gian | CÂU 3.1   /   DÙNG CHUNG CHO CÂU 3
-- Nhà xe muốn gọi từng khách đã mua vé Limousine chạy trong tháng 3. Tên khách ở HANHKHACH, ngày chạy ở CHUYENXE. Nối qua DONDATVE rồi CTDATVE.
-- Đi theo khóa từ bảng chứa cột cần hiện   LIỆT KÊ
/*
select distinct a.<Ma>, a.<Ten>
from <BangA> a
join <BangB> b on b.<KhoaNgoai> = a.<Ma>
join <BangC> c on <Noi_b_c>
where <DieuKien>
  and <CotNgay> >= '<DauKy>' and <CotNgay> < '<DauKySau>'
order by a.<Ten> asc, a.<Ma> asc
*/

-- Từ khóa | Đọc thành lời
-- select / from / as | Hiện cột nào, lấy ở bảng nào, đặt tên ngắn ra sao?
-- join hoặc inner join | Chỉ giữ cặp khớp. on nêu hai cột dùng để nối.
-- left join / right join | Giữ đủ bên trái hoặc bên phải, phía thiếu nhận null.
-- distinct | Bỏ dòng trùng trên tất cả cột đã chọn.
-- where / and / or | Lọc dòng, đúng đồng thời hoặc ít nhất một điều kiện.
-- Chọn ngày theo sự kiện được hỏi   YYYYMMDD
-- Cụm từ | Điều kiện trên cột ngày d
-- Tháng 3 năm 2026 | d >= '20260301' and d < '20260401'
-- Sáu tháng đầu năm 2025 | d >= '20250101' and d < '20250701'
-- Quý III năm 2025 | d >= '20250701' and d < '20251001'
-- Từ năm 2024 đến hết 2025 | d >= '20240101' and d < '20260101'
-- Cùng ngày, có thể khác giờ | cast(<A> as date) = cast(<B> as date)
-- Lấy năm, tháng hoặc quý | year(d)    /    month(d)    /    datepart(quarter,d)
-- Tự kiểm   Chi đặt vé 31/03 lúc 22h, xe chạy và thu tiền ngày 01/04. Quý I tính đơn theo NgayDat. Theo NgayChay hoặc NgayTT thì lần này thuộc quý II.
-- Dễ sai   Đừng dùng <= ngày cuối kỳ lúc 0 giờ nếu cột có giờ. Với Resort 3.3, cast cả hai cột về date. Với trigger kiểm tra thời gian lưu trú, giữ giờ phút.

-- ====================================================================
-- TRANG 05 | Đếm và cộng theo từng nhóm | 3.2 RESORT, VÉ XE   /   THUẾ d
-- “Mỗi phòng” nghĩa là một dòng kết quả cho mỗi MaPH. P1 có hai đơn xác nhận, P2 không có đơn phù hợp. Nếu cần cả P2, hãy bắt đầu từ PHONG.
-- Giữ cả nhóm có số đếm bằng 0   LEFT JOIN + GROUP BY
/*
select a.<Ma>, a.<Ten>, count(b.<MaDon>) as SoLan,
       coalesce(sum(b.<Tien>), 0) as Tong
from <BangGoc> a
left join <BangPhatSinh> b on b.<Ma> = a.<Ma>
    and <DieuKienCuaB>
where <DieuKienCuaA>
group by a.<Ma>, a.<Ten>
order by SoLan desc, a.<Ma> asc
*/

-- Với Resort 3.2, a là PHONG, b là DATPHONG. Đếm b.MaDatPhong, hiện a.MaPH và a.LoaiPhong. Lọc năm và trạng thái ở on. Bỏ cột tính tổng, dấu phẩy trước nó và where nếu không cần.
-- Cần tính | Hàm hoặc mệnh đề
-- Số dòng / mã có giá trị | count(*)    /    count(MaDon)
-- Số đơn khác nhau | count(distinct MaDon)
-- Tổng / trung bình | sum(Tien)    /    avg(Tien)
-- Nhỏ nhất / lớn nhất | min(Tien)    /    max(Tien)
-- Thay tổng null bằng 0 | isnull(sum(Tien), 0) hoặc coalesce(sum(Tien), 0)
-- Chỉ nhóm có ít nhất 2 đơn | having count(distinct MaDon) >= 2
-- Đếm theo điều kiện trong một nhóm   CASE WHEN
/*
select <MaNhom>,
       sum(case when <DieuKien> then 1 else 0 end) as SoLan,
       sum(case when <DieuKien> then <Tien> else 0 end) as Tong
from <Nguon>
group by <MaNhom>
*/

-- Tự kiểm   where lọc từng dòng trước khi gom. having lọc nhóm sau group by. P2 có 0 đơn thì count(b.MaDon) bằng 0. count(*) vẫn đếm một dòng do left join tạo ra.
-- Dễ sai   An đặt D1 có 2 vé và trả 2 lần. Nối hai bảng con theo MaDon tạo 4 dòng. Hãy cộng tiền và đếm đơn riêng theo khách rồi mới nối. sum(distinct Tien) có thể bỏ mất hai khoản bằng nhau.

-- ====================================================================
-- TRANG 06 | Có cả hai, chỉ một hoặc một trong hai | 3.3 RESORT, VÉ XE   /   THUẾ c
-- Đơn D1 có Spa và Massage. D2 dùng Spa hai lần. D3 chỉ có Massage. Tập đơn dùng Spa là D1, D1, D2. Tập dùng Massage là D1, D3.
-- Đặt cùng một mã ở hai vế   THAY <PhepToan>
/*
select <Ma> from <NguonA> where <DieuKienA>
<PhepToan>
select <Ma> from <NguonB> where <DieuKienB>
*/

-- Phép toán | Dấu hiệu khi đọc đề | Kết quả minh họa
-- intersect | Vừa A vừa B, đồng thời | D1
-- except | Có A nhưng không có B | D2
-- union | Có A hoặc B, bỏ trùng | D1, D2, D3
-- union all | Gộp mọi lượt, giữ dòng trùng | D1 × 3, D2, D3
-- Hai vế phải cùng số cột, cùng thứ tự và kiểu tương thích. Đổi vế của except sẽ ra D3. Hỏi cùng hồ sơ thuế thì giữ cặp MaQT, MaNNT ở cả hai vế.
-- Cùng một đơn phải có đủ hai loại   CÁCH KHÁC CHO INTERSECT
/*
select <MaDon>
from <NguonDaNoi>
where <CotLoai> in ('<A>', '<B>') and <DieuKienChung>
group by <MaDon>
having count(distinct <CotLoai>) = 2
*/

-- Resort 3.3 dùng MaDatPhong, TenDV và hai tên Spa, Massage. Lọc phòng Deluxe và so cùng ngày nhận phòng trước khi gom. Vé xe 3.3 đổi sang MaDon và TuyenDuong.
-- Chưa từng có dòng phù hợp   NOT EXISTS
/*
select a.<Ma> from <BangGoc> a
where not exists (
    select 1 from <ChiTiet> b
    where b.<Ma> = a.<Ma> and <DieuKienB>
)
*/

-- Dễ sai   Một dòng không thể có TenDV vừa là Spa vừa là Massage. in mới chỉ giữ một trong hai loại. Phải gom theo đúng mã rồi đếm đủ hai tên. Với not in, chú ý null trong tập con.

-- ====================================================================
-- TRANG 07 | Đủ tất cả thành viên của một tập | 3.3 PHÒNG TRỌ   /   3.5 VÉ XE   /   THUẾ e
-- Hồ sơ của Chi có Lương, Lương. Hồ sơ của Duy có Lương, Thưởng. Danh mục bắt buộc chỉ gồm Lương và Thưởng. Cả hai có hai dòng nhưng chỉ Duy có đủ hai loại.
-- Xác định ba bảng trước khi viết   PHÉP CHIA
-- Bài toán | A cần trả về | B cần đủ | X nối A với B
-- Thuế e | Người nộp thuế | Loại chịu thuế | Hồ sơ nối thu nhập
-- Phòng trọ 3.3 | Người thuê | Kiốt 40 m² | Hợp đồng thuê
-- Vé xe 3.5 | Chuyến xe | Top 3 khách | Đơn nối chi tiết
-- Cách 1   Không tồn tại thành viên bị thiếu   HAI LẦN NOT EXISTS
/*
select a.<MaA>, a.<TenA>
from <BangA> a
where <LocA> and not exists (
    select 1 from <BangB> b
    where <LocB> and not exists (
        select 1 from <NguonX> x
        where x.<MaA> = a.<MaA> and x.<MaB> = b.<MaB>
          and <LocX>
    )
)
*/

-- Đọc từ trong ra ngoài. Với mỗi A, lớp trong giữ các B chưa có dòng nối. Lớp ngoài giữ A nếu danh sách thiếu rỗng. Bỏ điều kiện phụ không dùng và bỏ luôn chữ and đi kèm.
-- Cách 2   Đếm số mã bắt buộc đã khớp   KHI TẬP B KHÁC RỖNG
/*
;with B as (
    select distinct <MaB> as K from <BangB>
    where <LocB> and <MaB> is not null
)
select x.<MaA> from <NguonX> x
join B b on b.K = x.<MaB>
where <LocX>
group by x.<MaA>
having count(distinct x.<MaB>) = (select count(*) from B)
*/

-- Dễ sai   Phải nối với B trước khi đếm. A, B, D không thể thay cho A, B, C. Nếu tập bắt buộc rỗng, cách 1 giữ mọi A đạt điều kiện ngoài, cách 2 không trả dòng nào.

-- ====================================================================
-- TRANG 08 | Ít nhất, nhiều nhất và đồng hạng | CÂU 3.4–3.5   /   THUẾ f
-- An có 2 đơn, Bình 2 đơn, Chi 1 đơn. “Ít nhất 2 đơn” là điều kiện ngưỡng. “Ít đơn nhất” là so sánh các nhóm. “Nhiều đơn nhất” phải giữ cả An và Bình nếu tính đồng hạng.
-- Xác định đại lượng cần so sánh   TOP + ORDER BY
-- Đề hỏi | Cách viết
-- Có từ 2 đơn trở lên | having count(distinct MaDon) >= 2
-- Số đơn nhiều nhất | top (1) with ties … order by count(*) desc
-- Tổng tiền ít nhất | top (1) with ties … order by sum(Tien) asc
-- Đúng 3 khách chi nhiều nhất | top (3) … order by sum(Tien) desc, MaKH asc
-- Chỉ hỏi giá trị cao nhất | max(Tien)
-- Lọc nhóm đủ điều kiện rồi chọn mức đầu   KHUNG DÙNG CHUNG
/*
select top (1) with ties <MaNhom>, sum(<Tien>) as Tong
from <Nguon>
where <LocDong>
group by <MaNhom>
having count(distinct <MaLan>) >= <Nguong>
order by Tong <asc_hoac_desc>
*/

-- Bỏ having nếu không có ngưỡng. Nếu đề cần tên, nối bảng chứa tên và đưa cả mã lẫn tên vào group by. Muốn lấy mọi dòng đồng hạng thì chỉ xếp theo đại lượng xét hạng.
-- So sánh với mọi nhóm   CÁCH KHÁC CHO NHIỀU NHẤT
/*
select <MaNhom>, count(*) as SoLan
from <Nguon> where <LocDong>
group by <MaNhom>
having count(*) >= all (
    select count(*) from <Nguon> where <LocDong>
    group by <MaNhom>
)
*/

-- Tự kiểm   Với các mốc 200 và 300, giá trị 250 thỏa >= any vì đạt ít nhất một mốc. Nó không thỏa >= all vì còn thiếu mốc 300. Dùng <= all để tìm mức thấp nhất.
-- Dễ sai   Thuế f cần lọc MaQT có hơn 1 lần đóng rồi mới cộng thu nhập. Nếu nối 2 lần đóng với 3 khoản thu nhập theo MaQT, bạn sẽ cộng 6 dòng thay vì 3.

-- ====================================================================
-- TRANG 09 | Hai bước xếp hạng và top 3 | CÂU 3.4–3.5   /   RESORT
-- Khi đề mở đầu bằng “trong các…”, hãy tạo tập ứng viên trước. with đặt tên cho kết quả tạm dùng trong câu lệnh kế tiếp. Dấu ; trước with kết thúc lệnh liền trước nếu có.
-- Dịch vụ nhiều nhất rồi chọn đơn có tổng thấp nhất   3.4
/*
;with Q3 as (
    select MaDV, MaDatPhong, sum(SoLuong) as SL
    from CTDICHVU
    where NgaySuDung >= '20250701' and NgaySuDung < '20251001'
    group by MaDV, MaDatPhong
), Dau as (
    select top (1) with ties MaDV from Q3
    group by MaDV order by sum(SL) desc
), Tien as (
    select MaDatPhong, sum(ThanhTien) as TongTienDichVu
    from CTDICHVU group by MaDatPhong
)
select top (1) with ties v.MaDV, v.TenDV,
       q.MaDatPhong, t.TongTienDichVu
from Q3 q join Dau h on h.MaDV = q.MaDV
join DICHVU v on v.MaDV = q.MaDV
join Tien t on t.MaDatPhong = q.MaDatPhong
where t.TongTienDichVu is not null
order by t.TongTienDichVu asc
*/

-- Q3 gom theo từng dịch vụ trong từng đơn. Tien cộng mọi dịch vụ của đơn, kể cả ngoài quý. Muốn tìm cực trị riêng từng khách, nối truy vấn con tính max hoặc min theo mã khách.
-- Dịch vụ được cả ba phòng dẫn đầu sử dụng   3.5
/*
;with X as (
    select d.MaPH, c.MaDV, c.ThanhTien
    from DATPHONG d join CTDICHVU c on c.MaDatPhong = d.MaDatPhong
    where d.TrangThai = N'Đã xác nhận' and d.MaPH is not null
), P as (
    select top (3) MaPH from X group by MaPH
    having sum(ThanhTien) is not null
    order by sum(ThanhTien) desc, MaPH asc
)
select v.MaDV, v.TenDV
from X join P on P.MaPH = X.MaPH
join DICHVU v on v.MaDV = X.MaDV
where v.TenDV <> N'Massage'
group by v.MaDV, v.TenDV
having count(distinct X.MaPH) = 3
*/

-- Dễ sai   Massage vẫn góp vào tiền xếp hạng phòng. Chỉ loại ở bước cuối. Đếm 3 mã phòng khác nhau vì một phòng có thể dùng dịch vụ nhiều lần.

-- ====================================================================
-- TRANG 10 | Tra theo từ khóa trong đề | BẤM VÀO TỪNG DÒNG ĐỂ MỞ
-- Gạch dưới đối tượng cần hiện, cột thời gian và điều kiện. Ví dụ “từng phòng có ít nhất 2 đơn năm 2025” cần lọc ngày trước, gom theo MaPH rồi mới lọc số đơn.
-- Đọc đề từ trái sang phải   CÁC SỐ CÂU CÓ THỂ ĐỔI VỊ TRÍ
-- Đề có cụm từ nào? | Chọn khung hoặc lệnh | Tr.
-- Tạo CSDL, tạo bảng, khóa ghép | create, primary key, references | 01
-- Hai cột trỏ về cùng một bảng | Hai khóa ngoại, hai lần references | 01
-- Nếu A thì B, chỉ nhận, khoảng | check, not A or B, in, between | 02
-- Bắt đầu, chứa, chỉ có chữ số | like, not like, [^0-9] | 02
-- Thêm, sửa, báo lỗi, hủy | after, inserted, if exists, rollback | 03
-- Cập nhật tổng sau khi ghi | update, sum, inserted, deleted | 03
-- Liệt kê, đã từng, không trùng | join, where, distinct | 04
-- Cùng ngày, tháng, quý, năm | cast hoặc khoảng từ đầu kỳ đến trước kỳ sau | 04
-- Mỗi, từng, kể cả chưa có | left join, group by, count(khóa bên phải) | 05
-- Tổng, số lần, trung bình | sum, count, avg | 05
-- Ít nhất N lần, trên N đơn | having count(...) >= N hoặc > N | 05
-- Vừa A vừa B, có cả hai | intersect hoặc in và đếm đủ 2 loại | 06
-- Có A nhưng chưa có B | except hoặc not exists | 06
-- Gộp danh sách, giữ mọi lượt | union hoặc union all | 06
-- Tất cả, đủ mọi thành viên | Hai lần not exists hoặc count(distinct ...) | 07
-- Lớn nhất, thấp nhất, đồng hạng | top (1) with ties, desc hoặc asc | 08
-- So với mọi số, ít nhất một số | all hoặc any | 08
-- Trong nhóm cao nhất, tìm… | with tạo tập đầu, truy vấn sau xếp tiếp | 09
-- Được cả ba khách, phòng top 3 | top (3), nối nhóm rồi đếm 3 mã khác nhau | 09
-- Chia giờ   Gợi ý cho 75 phút. Dành 15 phút tạo bảng và khóa, 15 phút cho check và trigger, 35 phút truy vấn, 10 phút kiểm tra. Nếu bí một câu, làm câu sau trước.
-- Trước khi nộp   Thay hết <...>. Kiểm tra dấu phẩy, điều kiện on, cột ngày, các cột group by và chiều sắp xếp. Chạy từng câu riêng. Tài liệu dùng để ôn và tra cứu khi được phép.
