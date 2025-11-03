
-- QUẢN LÝ THƯ VIỆN

-- 1. TẠO DATABASE & SCHEMA

-- Tạo database
CREATE DATABASE library_management;

-- Kết nối vào database vừa tạo
USE library_management;

CREATE SCHEMA library;

SET search_path TO library;

-- 2. TẠO CÁC BẢNG CHÍNH

-- 2.1 Bảng quản lý thành viên
CREATE TABLE library.members (
    member_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    birth_date DATE,
    address TEXT,
    status VARCHAR(10) DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
    join_date DATE NOT NULL DEFAULT CURRENT_DATE

-- 2.2 Bảng thể loại sách
CREATE TABLE library.genres (
    genre_id SERIAL PRIMARY KEY,
    genre_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 2.3 Bảng tác giả
CREATE TABLE library.authors (
    author_id SERIAL PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    biography TEXT
);

-- 2.4 Bảng sách
CREATE TABLE library.books (
    book_id SERIAL PRIMARY KEY,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(200) NOT NULL,
    publication_year INTEGER CHECK (publication_year >= 1000 AND publication_year <= 2100),
    publisher VARCHAR(100),
    total_copies INTEGER NOT NULL CHECK (total_copies >= 0),
    available_copies INTEGER NOT NULL CHECK (available_copies >= 0),
    genre_id INT NOT NULL REFERENCES library.genres(genre_id) ON DELETE CASCADE
);

-- 2.5 Bảng mối quan hệ N-N giữa sách và tác giả
CREATE TABLE library.book_authors (
    book_id INT REFERENCES library.books(book_id) ON DELETE CASCADE,
    author_id INT REFERENCES library.authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

-- 2.6 Bảng phiếu mượn
CREATE TABLE library.borrow_slips (
    slip_id SERIAL PRIMARY KEY,
    member_id INT NOT NULL REFERENCES library.members(member_id) ON DELETE CASCADE,
    borrow_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE,
    CHECK (due_date >= borrow_date)
);

-- 2.7 Bảng chi tiết mượn (quan hệ N-N giữa phiếu và sách)
CREATE TABLE library.borrow_details (
    slip_id INT REFERENCES library.borrow_slips(slip_id) ON DELETE CASCADE,
    book_id INT REFERENCES library.books(book_id) ON DELETE CASCADE,
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (slip_id, book_id)
);

-- ==================================================
-- 3. DỮ LIỆU MẪU (Sample Data)
-- ==================================================

-- Thêm thể loại
INSERT INTO library.genres (genre_name, description)
VALUES 
('Khoa học', 'Sách nghiên cứu khoa học tự nhiên'),
('Văn học', 'Tác phẩm văn học cổ điển và hiện đại'),
('Lịch sử', 'Tư liệu và phân tích lịch sử');

-- Thêm tác giả
INSERT INTO library.authors (author_name, biography)
VALUES
('Nguyễn Nhật Ánh', 'Nhà văn Việt Nam nổi tiếng với tác phẩm thiếu nhi.'),
('Stephen Hawking', 'Nhà vật lý học thiên tài, tác giả “Lược sử thời gian”.'),
('Yuval Noah Harari', 'Tác giả “Sapiens”, nhà sử học người Israel.');

-- Thêm sách
INSERT INTO library.books (isbn, title, publication_year, publisher, total_copies, available_copies, genre_id)
VALUES
('9786042099002', 'Mắt biếc', 1990, 'NXB Trẻ', 10, 8, 2),
('9780553380163', 'A Brief History of Time', 1988, 'Bantam Books', 7, 5, 1),
('9780062316097', 'Sapiens: A Brief History of Humankind', 2011, 'Harper', 6, 4, 3);

-- Gán tác giả cho sách
INSERT INTO library.book_authors (book_id, author_id) VALUES
(1, 1),
(2, 2),
(3, 3);

-- Thêm thành viên
INSERT INTO library.members (full_name, email, phone, birth_date, address, status)
VALUES
('Trần Minh Quân', 'quan.tran@example.com', '0905123456', '2000-06-10', 'Hà Nội', 'active'),
('Lê Thu Hằng', 'hang.le@example.com', '0906789123', '1999-09-05', 'Đà Nẵng', 'active');

-- Tạo phiếu mượn
INSERT INTO library.borrow_slips (member_id, borrow_date, due_date)
VALUES
(1, '2025-11-01', '2025-11-15'),
(2, '2025-11-02', '2025-11-20');

-- Chi tiết phiếu mượn
INSERT INTO library.borrow_details (slip_id, book_id, quantity)
VALUES
(1, 1, 1),
(1, 2, 1),
(2, 3, 1);

-- ==================================================
-- 4. CÁC LỆNH KIỂM TRA THỰC HÀNH
-- ==================================================

-- Xem danh sách tất cả thành viên
SELECT * FROM library.members;

-- Xem danh sách sách cùng thể loại
SELECT b.title, g.genre_name 
FROM library.books b
JOIN library.genres g ON b.genre_id = g.genre_id;

-- Xem chi tiết mượn sách
SELECT m.full_name, b.title, s.borrow_date, s.due_date, s.return_date
FROM library.borrow_slips s
JOIN library.members m ON s.member_id = m.member_id
JOIN library.borrow_details d ON s.slip_id = d.slip_id
JOIN library.books b ON d.book_id = b.book_id;

-- Thống kê số sách còn lại
SELECT title, total_copies, available_copies FROM library.books;

