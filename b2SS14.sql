DELIMITER //

CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN
-- Thao tắc 1: Giải phóng giường cũ
UPDATE Beds SET patient_id = NULL WHERE patient_id = p_patient_id;

-- Thao tắc 2: Gắn giường mới
UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id;
END //

DELIMITER ;

-- Đang vi phạm tính chất Atomicity (Tính nguyên tử) trong ACID.

-- Vì nếu thao tác giải phóng giường cũ thành công nhưng gắn giường mới bị lỗi thì bệnh nhân sẽ bị “lơ lửng”,
--  dữ liệu rơi vào trạng thái không hoàn chỉnh

-- Sửa code 
drop procedure if exists TransferBed;

delimiter $$

create procedure TransferBed (
	in p_patient_id int,
    in p_new_bed_id int
) 
begin 
	-- nếu như xảy ra lỗi thì sẽ rollback luôn tại đay
	declare exit handler for sqlexception	
	begin
		rollback;
	end;
    
    start transaction;
    -- giải phóng giuơngf cũ
    update Beds
    set patient_id = null
    where patient_id = p_patient_id;
    
    -- gán giường mưới
    update Beds
    set patient_id = p_patient_id
    where bed_id = p_new_bed_id;
    
    commit;
    
end $$
delimiter ;
