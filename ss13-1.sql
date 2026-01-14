create table users (
	user_id int auto_increment primary key,
    username varchar(50) unique not null,
    email varchar(100) unique not null,
    created_at date,
    follower_count int default 0,
    post_count int default 0
);

create table posts (
	post_id int auto_increment primary key,
    user_id int,
    content text,
    created_at datetime,
    like_count int default 0,
    foreign key (user_id) references users(user_id) 
		on delete cascade
);

INSERT INTO users (username, email, created_at) 
VALUES
	('alice', 'alice@example.com', '2025-01-01'),
	('bob', 'bob@example.com', '2025-01-02'),
	('charlie', 'charlie@example.com', '2025-01-03');
    
delimiter // 
create trigger up_post_count
after insert on users
for each row 
begin
	update users
    set post_count = post_count + 1
    where user_id = new.user_id;
end
// delimiter ;

delimiter // 
create trigger down_post_count
after delete on users
for each row 
begin
	update users
    set post_count = post_count - 1
    where user_id = new.user_id;
end
// delimiter ;

INSERT INTO posts (user_id, content, created_at) VALUES
(1, 'Hello world from Alice!', '2025-01-10 10:00:00'),
(1, 'Second post by Alice', '2025-01-10 12:00:00'),
(2, 'Bob first post', '2025-01-11 09:00:00'),
(3, 'Charlie sharing thoughts', '2025-01-12 15:00:00');

SELECT * FROM users;

delete from posts 
where post_id = 2;