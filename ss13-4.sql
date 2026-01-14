create table post_history (
    history_id int auto_increment primary key,
    post_id int not null,
    old_content text,
    new_content text,
    changed_at datetime,
    changed_by_user_id int,
	foreign key (post_id)
        references posts(post_id)
        on delete cascade
);


delimiter //
create trigger before_post_update
before update on posts
for each row
begin
    if old.content <> new.content then
        insert into post_history (
            post_id,
            old_content,
            new_content,
            changed_at,
            changed_by_user_id
        )
        values (
            old.post_id,
            old.content,
            new.content,
            now(),
            old.user_id
        );
    end if;
end
//delimiter ;

delimiter //
create trigger after_post_delete_log
after delete on posts
for each row
begin
    insert into post_history (
        post_id,
        old_content,
        new_content,
        changed_at,
        changed_by_user_id
    )
    values (
        old.post_id,
        old.content,
        null,
        now(),
        old.user_id
    );
end
//delimiter ;

update posts
set content = 'bai viet 1'
where post_id = 1;

update posts
set content = 'bai viet 2'
where post_id = 2;

select * from post_history
order by changed_at desc;

insert into likes (user_id, post_id) values (2, 1);
select post_id, like_count from posts where post_id = 1;

update posts
set content = 'sua lan nua'
where post_id = 1;

select post_id, like_count from posts where post_id = 1;

delete from posts where post_id = 1;

select * from post_history;
