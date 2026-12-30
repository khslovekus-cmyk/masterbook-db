-- =====================================================================
-- 마스터책방 DB  |  04. 제약조건 검증 (모든 문장이 "오류가 나야 정상")
-- DBeaver에서는 문장 하나씩 커서를 두고 Ctrl+Enter로 실행해 오류 메시지를 캡처한다
-- =====================================================================
SET search_path TO masterbook;

-- T1. 판매가 > 정가  → ck_book_price 위반
INSERT INTO book VALUES ('9791100000097', '테스트', 1, '2026-01-01', 10000, 12000, 100, 1);
-- T2. 아이디 중복 → uq_member_login 위반
INSERT INTO member (login_id, name, email) VALUES ('kimbook', '홍길동', 'hong@example.com');
-- T3. 없는 회원 등급 → ck_member_grade 위반
INSERT INTO member (login_id, name, email, grade) VALUES ('newuser', '홍길동', 'hong@example.com', 'VIP');
-- T4. 기본 배송지 두 개 → uq_address_default 위반
INSERT INTO address (member_id, address_seq, alias, zipcode, address, is_default) VALUES (2, 2, '회사', '12345', '서울', TRUE);
-- T5. 장바구니 같은 도서 두 줄 → pk_cart 위반 (같은 도서는 한 줄로 합쳐야 함)
INSERT INTO cart (member_id, isbn, quantity) VALUES (1, '9791100000035', 1);
-- T6. 주문상세에 새 책과 중고 상품을 동시에 → ck_od_one_product 위반
INSERT INTO order_detail VALUES (9, 3, '9791100000011', 2, 1, 7500);
-- T7. 중고 상품 수량 2 → ck_od_used_qty 위반
INSERT INTO order_detail VALUES (9, 3, NULL, 2, 2, 7500);
-- T8. 별점 6 → ck_review_rating 위반
INSERT INTO review (member_id, isbn, rating, content) VALUES (3, '9791100000080', 6, '최고');
-- T9. 같은 도서에 리뷰 두 번 → uq_review_once 위반
INSERT INTO review (member_id, isbn, rating, content) VALUES (1, '9791100000011', 4, '두 번째 리뷰');
-- T10. 구매하지 않은 도서에 리뷰 → 트리거 trg_review_purchased
INSERT INTO review (member_id, isbn, rating, content) VALUES (5, '9791100000066', 5, '안 샀지만 리뷰');
-- T11. 같은 리뷰에 공감 두 번 → pk_review_like 위반
INSERT INTO review_like (review_id, member_id) VALUES (1, 2);
-- T12. 자기 리뷰에 공감 → 트리거 trg_review_like_not_self
INSERT INTO review_like (review_id, member_id) VALUES (1, 1);
-- T13b. 자기 자신을 상위 카테고리로 → ck_category_parent 위반
UPDATE category SET parent_id = 3 WHERE category_id = 3;
-- T13. 품질 등급 '하' → ck_used_item_qual 위반
INSERT INTO used_item (isbn, seller_id, quality, price) VALUES ('9791100000011', 3, '하', 3000);

-- T14. 주문 삭제 시 주문상세도 삭제 (ON DELETE CASCADE) → 오류 없이 상세 0건이 나와야 정상
BEGIN;
DELETE FROM orders WHERE order_id = 7;
SELECT COUNT(*) AS 주문7_상세건수 FROM order_detail WHERE order_id = 7;
ROLLBACK;
