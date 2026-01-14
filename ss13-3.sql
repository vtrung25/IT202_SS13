delimiter //
create trigger before_like_insert
before insert on likes
for each row
begin
    declare post_owner int;

    select user_id into post_owner
    from posts
    where post_id = new.post_id;
end
// delimiter ;

delimiter //
create trigger after_like_insert
after insert on likes
for each row
begin
    update posts
    set like_count = like_count + 1
    where post_id = new.post_id;
end
delimiter ;

delimiter //
create trigger after_like_delete
after delete on likes
for each row
begin
    update posts
    set like_count = greatest(like_count - 1, 0)
    where post_id = old.post_id;
end
//delimiter ;

delimiter //
create trigger after_like_update
after update on likes
for each row
begin
    if old.post_id <> new.post_id then
        update posts
        set like_count = greatest(like_count - 1, 0)
        where post_id = old.post_id;

        update posts
        set like_count = like_count + 1
        where post_id = new.post_id;
    end if;
end
// delimiter ;


insert into likes (user_id, post_id)
values (2, 1);

select post_id, like_count from posts where post_id = 1;

update likes
set post_id = 3
where user_id = 2 and post_id = 1;

select post_id, like_count
from posts
where post_id in (1, 3);

delete from likes
where user_id = 2 and post_id = 3;

select post_id, like_count from posts where post_id = 3;

select * from posts;
select * from user_statistics;
