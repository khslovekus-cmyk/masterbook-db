-- =====================================================================
-- 마스터책방 DB  |  03. 검증 질의 5개 (PostgreSQL)
-- 공통 규칙: 판매 수량·금액은 '취소' 주문을 빼고 계산하며, 새 책과 중고 상품을 모두 포함한다
--           (중고 상품은 used_item.isbn으로 도서를 찾는다)
-- =====================================================================
SET search_path TO masterbook;

-- Q1. 이번 달 판매 수량 기준 베스트셀러 상위 10권
SELECT b.isbn,
       b.title                AS 제목,
       SUM(od.quantity)       AS 판매수량
  FROM orders o
  JOIN order_detail od ON od.order_id = o.order_id
  LEFT JOIN used_item u ON u.item_id = od.item_id
  JOIN book b          ON b.isbn = COALESCE(od.isbn, u.isbn)
 WHERE o.status <> '취소'
   AND o.ordered_at >= DATE '2026-12-01'
   AND o.ordered_at <  DATE '2027-01-01'
 GROUP BY b.isbn, b.title
 ORDER BY 판매수량 DESC, b.title
 LIMIT 10;

-- Q2. 회원별 총 구매 금액과 현재 등급 (취소된 주문 제외, 구매가 없으면 0원)
SELECT m.member_id                                   AS 회원번호,
       m.name                                        AS 이름,
       m.grade                                       AS 현재등급,
       COALESCE(SUM(od.quantity * od.unit_price), 0) AS 총구매금액
  FROM member m
  LEFT JOIN orders o        ON o.member_id = m.member_id AND o.status <> '취소'
  LEFT JOIN order_detail od ON od.order_id = o.order_id
 GROUP BY m.member_id, m.name, m.grade
 ORDER BY 총구매금액 DESC;

-- Q3. 리뷰가 5개 이상이고 평균 별점이 4.0 이상인 도서
SELECT b.isbn,
       b.title                AS 제목,
       COUNT(*)               AS 리뷰수,
       ROUND(AVG(r.rating), 2) AS 평균별점
  FROM book b
  JOIN review r ON r.isbn = b.isbn
 GROUP BY b.isbn, b.title
HAVING COUNT(*) >= 5 AND AVG(r.rating) >= 4.0;

-- Q4. 한 번도 팔리지 않은 도서 (취소 주문은 팔린 것으로 보지 않음)
SELECT b.isbn, b.title AS 제목, b.sale_price AS 판매가, b.stock AS 재고
  FROM book b
 WHERE NOT EXISTS (
        SELECT 1
          FROM orders o
          JOIN order_detail od ON od.order_id = o.order_id
          LEFT JOIN used_item u ON u.item_id = od.item_id
         WHERE o.status <> '취소'
           AND COALESCE(od.isbn, u.isbn) = b.isbn
       )
 ORDER BY b.isbn;

-- Q5. 특정 도서의 새 책 판매가와 판매 중인 중고 상품의 최저가 (예: ISBN 9791100000011)
SELECT b.isbn,
       b.title         AS 제목,
       b.sale_price    AS 새책판매가,
       MIN(u.price)    AS 중고최저가,
       COUNT(u.item_id) AS 판매중중고수
  FROM book b
  LEFT JOIN used_item u ON u.isbn = b.isbn AND u.status = '판매중'
 WHERE b.isbn = '9791100000011'
 GROUP BY b.isbn, b.title, b.sale_price;
