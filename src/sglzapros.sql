create table publisher(
                          id serial primary key,
                          name varchar
);
create table language(
                         id serial primary key,
                         language varchar
);
create type gender as enum('Male', 'Female');
create table author(
                       id serial primary key,
                       first_name varchar,
                       last_name varchar,
                       email varchar unique,
                       date_of_birth date,
                       country varchar,
                       gender gender
);
create type genre as enum ('DETECTIV', 'ROMANTIC', 'HORROR');
create table book(
                     id serial primary key,
                     name varchar,
                     country varchar,
                     published_year date,
                     price numeric,
                     genre genre,
                     publisher_id int references publisher(id),
                     language_id int references language(id),
                     author_id int references author(id)
);
-- 1. Publishers
INSERT INTO publisher (name)
VALUES
    ('Penguin Random House'),
    ('HarperCollins'),
    ('Macmillan Publishers'),
    ('Simon & Schuster'),
    ('Hachette Livre');

-- 2. Languages
INSERT INTO language (language)
VALUES
    ('English'),
    ('Russian'),
    ('French'),
    ('German'),
    ('Spanish');

-- 3. Authors
INSERT INTO author (first_name, last_name, email, date_of_birth, country, gender)
VALUES
    ('Arthur', 'Conan Doyle', 'arthur.doyle@mail.com', '1859-05-22', 'United Kingdom', 'Male'),
    ('Agatha', 'Christie', 'agatha.christie@mail.com', '1890-09-15', 'United Kingdom', 'Female'),
    ('Stephen', 'King', 'stephen.king@mail.com', '1947-09-21', 'USA', 'Male'),
    ('Jane', 'Austen', 'jane.austen@mail.com', '1775-12-16', 'United Kingdom', 'Female'),
    ('Victor', 'Hugo', 'victor.hugo@mail.com', '1802-02-26', 'France', 'Male');

-- 4. Books
INSERT INTO book(name, country, published_year, price, genre, publisher_id, language_id, author_id)
VALUES
    ('Sherlock Holmes: The Hound of the Baskervilles', 'United Kingdom', '1902-04-01', 15.99, 'DETECTIV', 1, 1, 1),
    ('Murder on the Orient Express', 'United Kingdom', '1934-01-01', 14.50, 'DETECTIV', 2, 1, 2),
    ('It', 'USA', '1986-09-15', 600, 'HORROR', 3, 1, 3),
    ('Pride and Prejudice', 'United Kingdom', '1813-01-28', 12.99, 'ROMANTIC', 4, 1, 4),
    ('Les Misérables', 'France', '1862-04-03', 18.50, 'ROMANTIC', 5, 3, 5),
    ('The Shining', 'USA', '1977-01-28', 17.25, 'HORROR', 3, 1, 3),
    ('And Then There Were None', 'United Kingdom', '1939-11-06', 550, 'DETECTIV', 2, 1, 2);

-- Китептердин атын, чыккан жылын, жанрын чыгарыныз.
select name,published_year, genre from book;
-- Авторлордун мамлекеттери уникалдуу чыксын.
select distinct country from author;
-- 2020-2023 жылдардын арасындагы китептер чыксын.
select * from book  b where extract(year from b.published_year) between 1930 and 1940;
-- Детектив китептер жана алардын аттары чыксын.
select name, genre from book where genre = 'DETECTIV';
-- Автордун аты-жону author деген бир колонкага чыксын.
select concat(first_name, ' ', last_name) as author from author;
-- Германия жана Франциядан болгон авторлорду толук аты-жону менен сорттоп чыгарыныз.
select concat(author.first_name, ' ', author.last_name) as full_name, country from author
where country in ('USA','France') order by full_name desc;
-- Романдан башка жана баасы 500 дон кичине болгон китептердин аты, олкосу, чыккан жылы, баасы жанры чыксын..
select name, country, published_year, price, genre from book where genre not in ('ROMANTIC')
                                                               and price < 500;
-- Бардык кыз авторлордун биринчи 3 ну чыгарыныз.
select * from author where gender = 'Female' limit 3;
-- Почтасы .com мн буткон, аты 4 тамгадан турган, кыз авторлорду чыгарыныз.
select * from author where gender = 'Female' and email like ('%.com') and length(first_name) = 4;
-- Бардык олколорду жана ар бир олкодо канчадан автор бар экенин
-- чыгаргыла.
select country, count(author) as author from author group by country;
-- Уч автор бар болгон олколорду аты мн сорттоп чыгарыныз.
select country, count(author) from author group by country having count(author) = 3 order by country desc;
-- 11. Ар бир жанрдагы китептердин жалпы суммасын чыгарыныз
select genre, sum(price) as sum from book group by genre order by sum desc;
-- 12. Роман жана Детектив китептеринин эн арзан бааларын чыгарыныз
select genre, min(price) as mim_price from book where genre in ('ROMANTIC','DETECTIV') group by genre;
-- 13.История жана Биографиялык китептердин сандарын чыгарыныз
select genre, count(genre) as total_genre from book group by genre;
-- 14.Китептердин , издательстволордун аттары жана тили чыксын
select b.name, p.name, l.language from book b
                                           join publisher p on b.publisher_id = p.id
                                           join language l on b.language_id = l.id;
-- 15.Авторлордун бардык маалыматтары жана издательстволору чыксын,
-- издательство болбосо null чыксын
select a.*, p.name from author a  left join book b on a.id = b.author_id
                                  left join publisher p on b.publisher_id = p.id;
-- 16.Авторлордун толук аты-жону жана китептери чыксын, китеби жок
-- болсо null чыксын.
select concat(first_name, ' ', last_name) as full_name, b.name from author a
                                                                        left join book b on a.id = b.author_id;
-- 17.Кайсы тилде канча китеп бар экендиги ылдыйдан ойлдого сорттолуп чыксын.
select l.language, count(b.*) from book b join language l on b.language_id = l.id
group by language order by language desc;
-- 18.Издательствонун аттары жана алардын тапкан акчасынын оточо
-- суммасы тегеректелип чыгарылсын.
select p.name, round(avg(b.price), 2) as sum from publisher p
    join book b on p.id = b.publisher_id group by p.name order by sum desc;
-- 19.2010-2015 жылдардын арасындагы китептер жана автордун аты- фамилиясы чыксын.
select a.first_name, a.last_name, b.name, b.published_year from author a
                                                                    join book b on a.id = b.author_id
where extract(year from b.published_year) between 1900 and 1935;
-- 20.2010-2015 жылдардын арасындагы китептердин авторлорунун толук
-- аты-жону жана алардын тапкан акчаларынын жалпы суммасы чыксын.
select a.first_name, a.last_name, sum(b.price) as total_sum from author a join book b on a.id = b.author_id
where extract(year from b.published_year) between 1900 and 1990 group by a.first_name, a.last_name;