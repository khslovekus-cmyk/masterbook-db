# masterbook-db

オンライン中古書店を想定したデータベース設計です。

## 概要
- DBMS：PostgreSQL
- テーブル数：14
- 新品と会員が出品した中古品を、1つの注文で扱える設計

## ファイル構成
| ファイル | 内容 |
|---|---|
| ERD_chen.png | ERD（Chen記法） |
| sql/01_create_tables.sql | テーブル・トリガーの作成 |
| sql/02_insert_data.sql | サンプルデータ |
| sql/03_queries.sql | 集計・検索クエリ5件 |
| sql/04_constraint_tests.sql | 制約の動作確認 |

## 実行方法
01 → 02 → 03 の順に実行します。
01 は `masterbook` スキーマを削除して作り直します。
04 は1文ずつ実行し、T14 以外はエラーになれば正常です。

## 制作について
職業訓練の課題として作成しました。
設計・SQLの作成には生成AI（Claude）を活用し、DBeaverで実行して結果を確認しました。
