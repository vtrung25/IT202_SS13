delimiter //
create procedure add_user(
    in p_username varchar(50),
    in p_email varchar(100),
    in p_created_at datetime
)
begin
    insert into users (username, email, created_at)
    values (p_username, p_email, p_created_at);
end
//delimiter ;

delimiter 
//create trigger before_user_insert
before insert on users
for each row
begin
    -- kiểm tra email có @ và .
    if new.email not like '%@%.%' then
        signal sqlstate '45000'
        set message_text = 'email khong hop le';
    end if;

    -- kiểm tra username chỉ gồm chữ, số và _
    if new.username not regexp '^[a-zA-Z0-9_]+$' then
        signal sqlstate '45000'
        set message_text = 'username chi duoc chua chu, so va dau gach duoi';
    end if;
end
//delimiter ;

call add_user('nguyen_01', 'nguyen01@gmail.com', now());
call add_user('user2', 'user2@yahoo.com', now());

select * from users;
