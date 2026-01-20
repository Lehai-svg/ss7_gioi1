-- tao bang post
create table post (
    post_id serial primary key,
    user_id int not null,
    content text,
    tags text[],
    created_at timestamp default current_timestamp,
    is_public boolean default true
);

-- tao bang post_like
create table post_like (
    user_id int not null,
    post_id int not null,
    liked_at timestamp default current_timestamp,
    primary key (user_id, post_id)
);

-- chen du lieu gia cho post
insert into post (user_id, content, tags, created_at, is_public) values
(1, 'du lich da nang rat dep', array['travel','beach'], now() - interval '1 day', true),
(2, 'am thuc ha noi rat phong phu', array['food','travel'], now() - interval '2 days', true),
(1, 'du lich sapa mua dong', array['travel','mountain'], now() - interval '5 days', true),
(3, 'lap trinh postgresql co ban', array['tech','database'], now() - interval '10 days', true),
(2, 'chia se kinh nghiem du lich chau au', array['travel'], now() - interval '3 days', true),
(4, 'hoc tap va lam viec tu xa', array['life','work'], now() - interval '8 days', false),
(1, 'du lich phu quoc', array['travel','island'], now() - interval '6 days', true),
(3, 'review do an duong pho', array['food'], now() - interval '4 days', true),
(5, 'huong dan hoc sql', array['tech'], now() - interval '12 days', true),
(2, 'du lich mien tay', array['travel','river'], now() - interval '1 day', true),
(1, 'anh dep chuyen di bien', array['travel','photo'], now() - interval '7 days', true),
(4, 'ky niem chuyen di da lat', array['travel','memory'], now() - interval '9 days', true),
(3, 'chia se kinh nghiem lam viec', array['work'], now() - interval '2 days', true),
(5, 'du lich tu tuc tiet kiem', array['travel','tips'], now() - interval '6 days', true),
(2, 'am thuc mien trung', array['food'], now() - interval '11 days', true),
(1, 'hanh trinh du lich bui', array['travel'], now() - interval '5 days', true),
(4, 'hoc lap trinh web', array['tech'], now() - interval '3 days', true),
(5, 'du lich bang xe may', array['travel','experience'], now() - interval '4 days', true),
(3, 'chia se cuoc song hang ngay', array['life'], now() - interval '6 days', true),
(2, 'du lich bien mua he', array['travel','summer'], now() - interval '2 days', true);

-- chen du lieu gia cho post_like
insert into post_like (user_id, post_id) values
(1,1),(2,1),(3,1),
(1,2),(4,2),
(2,3),(3,3),
(1,5),(2,5),(3,5),
(4,7),(5,7),
(1,10),(2,10);

-- 1. toi uu tim kiem bai dang cong khai theo tu khoa
explain analyze
select *
from post
where is_public = true
  and content ilike '%du lich%';

-- tao expression index voi lower(content)
create index idx_post_content_lower
on post (lower(content));

-- truy van sau khi tao index
explain analyze
select *
from post
where is_public = true
  and lower(content) like '%du lich%';

-- 2. toi uu loc bai dang theo tags
explain analyze
select *
from post
where tags @> array['travel'];

-- tao gin index cho tags
create index idx_post_tags_gin
on post
using gin (tags);

-- truy van sau khi tao gin index
explain analyze
select *
from post
where tags @> array['travel'];

-- 3. toi uu tim bai dang moi trong 7 ngay gan nhat
create index idx_post_recent_public
on post (created_at desc)
where is_public = true;

-- kiem tra hieu suat
explain analyze
select *
from post
where is_public = true
  and created_at >= now() - interval '7 days'
order by created_at desc;

-- 4. chi muc tong hop (composite index)
create index idx_post_user_recent
on post (user_id, created_at desc);

-- truy van bai dang gan day cua ban be (theo user)
explain analyze
select *
from post
where user_id = 1
order by created_at desc;
