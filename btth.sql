create database socialnetworkdb;
use socialnetworkdb;

create table users (
	user_id int primary key auto_increment,
    username varchar(100),
    total_posts int default 0
);

create table posts (
    post_id int primary key auto_increment,
    user_id int,
    content text,
    created_at datetime,
    foreign key (user_id) references users(user_id)
);

create table post_audits (
    audit_id int primary key auto_increment,
    post_id int,
    old_content text,
    new_content text,
    changed_at datetime
);

-- KIỂM TRA NỘI DUNG BÀI VIẾT
drop trigger if exists tg_CheckPostContent
delimiter $$
create trigger tg_CheckPostContent
before insert on posts
for each row
begin
	if new.content is null
    or trim(new.content) = '' then
    signal sqlstate '45000' set message_text = 'Nội dung bài viết không được để trống!';
	end if;
end
$$

-- Tăng giá trị total_posts khi thêm mới bài viết thành công
drop trigger if exists tg_UpdatePostCountAfterInsert
delimiter $$
create trigger tg_UpdatePostCountAfterInsert
after insert on posts
for each row
begin
    update users
    set total_posts = total_posts + 1
    where user_id = new.user_id;
end
$$

-- Lưu nội dung bài viết vừa thay đổi
drop trigger if exists tg_LogPostChanges
delimiter $$
create trigger tg_LogPostChanges
after update on posts
for each row
begin
	insert into post_audits (
		post_id,
		old_content,
		new_content,
		changed_at 
    )
    values (
		old.post_id,
		old.content,
		new.content,
		now()
    );
end
$$

--  Giam giá trị total_posts khi xóa bài viết thành công
drop trigger if exists tg_UpdatePostCountAfterDelete;
delimiter $$
create trigger tg_UpdatePostCountAfterDelete
after delete on posts
for each row
begin
	update users
    set total_posts = total_posts - 1
    where user_id = old.user_id;
end
$$

insert into users (username, email, password, total_posts)
values ('test_user', 'test_user@gmail.com', '123456', 0);

insert into posts (user_id, content)
values (
    (select user_id from users where username = 'test_user'),
    'Bài viết thử nghiệm trigger'
);

insert into posts (user_id, content)
values (
    (select user_id from users where username = 'test_user'),
    ''
);

update posts
set content = 'Nội dung đã được chỉnh sửa'
where user_id = (select user_id from users where username = 'test_user')
limit 1;

delete from posts
where user_id = (select user_id from users where username = 'test_user');

