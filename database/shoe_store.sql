--
-- PostgreSQL database dump
--

\restrict rrKOU4HIG1RqnNNrE19X77r7oBD85frc2gh2qf4gYHEu9BDwEWLWDXEtybnavob

-- Dumped from database version 17.12 (Homebrew)
-- Dumped by pg_dump version 17.12 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: manufacturers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.manufacturers (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: manufacturers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.manufacturers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: manufacturers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.manufacturers_id_seq OWNED BY public.manufacturers.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id integer NOT NULL,
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0))
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    order_number integer NOT NULL,
    order_date date NOT NULL,
    delivery_date date NOT NULL,
    pickup_point_id integer NOT NULL,
    client_id integer NOT NULL,
    pickup_code character varying(20) NOT NULL,
    status character varying(50) NOT NULL,
    CONSTRAINT orders_check CHECK ((delivery_date >= order_date))
);


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: pickup_points; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pickup_points (
    id integer NOT NULL,
    address character varying(255) NOT NULL
);


--
-- Name: pickup_points_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pickup_points_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pickup_points_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pickup_points_id_seq OWNED BY public.pickup_points.id;


--
-- Name: product_extras; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_extras (
    product_id integer NOT NULL,
    extra_product_id integer NOT NULL,
    CONSTRAINT product_extras_check CHECK ((product_id <> extra_product_id))
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id integer NOT NULL,
    article character varying(30) NOT NULL,
    name character varying(200) NOT NULL,
    unit character varying(20) NOT NULL,
    price numeric(10,2) NOT NULL,
    supplier_id integer NOT NULL,
    manufacturer_id integer NOT NULL,
    category_id integer NOT NULL,
    discount integer DEFAULT 0 NOT NULL,
    stock_quantity integer DEFAULT 0 NOT NULL,
    description text,
    photo character varying(255),
    CONSTRAINT products_discount_check CHECK (((discount >= 0) AND (discount <= 100))),
    CONSTRAINT products_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT products_stock_quantity_check CHECK ((stock_quantity >= 0))
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: suppliers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.suppliers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: suppliers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.suppliers_id_seq OWNED BY public.suppliers.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    full_name character varying(150) NOT NULL,
    login character varying(100) NOT NULL,
    password_hash character varying(255) NOT NULL,
    role_id integer NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: manufacturers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.manufacturers ALTER COLUMN id SET DEFAULT nextval('public.manufacturers_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: pickup_points id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pickup_points ALTER COLUMN id SET DEFAULT nextval('public.pickup_points_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: suppliers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN id SET DEFAULT nextval('public.suppliers_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.categories (id, name) FROM stdin;
1	Женская обувь
2	Мужская обувь
\.


--
-- Data for Name: manufacturers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.manufacturers (id, name) FROM stdin;
1	Kari
2	Marco Tozzi
3	Рос
4	Rieker
5	Alessio Nesca
6	CROSBY
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_items (id, order_id, product_id, quantity) FROM stdin;
1	1	1	2
2	1	2	2
3	2	3	1
4	2	4	1
5	3	5	10
6	3	6	10
7	4	7	5
8	4	8	4
9	5	1	2
10	5	2	2
11	6	3	1
12	6	4	1
13	7	5	10
14	7	6	10
15	8	7	5
16	8	8	4
17	9	9	5
18	9	10	1
19	10	11	5
20	10	12	5
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, order_number, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status) FROM stdin;
1	1	2025-02-27	2025-04-20	1	4	901	Завершен
2	2	2022-09-28	2025-04-21	11	1	902	Завершен
3	3	2025-03-21	2025-04-22	2	2	903	Завершен
4	4	2025-02-20	2025-04-23	11	3	904	Завершен
5	5	2025-03-17	2025-04-24	2	4	905	Завершен
6	6	2025-03-01	2025-04-25	15	1	906	Завершен
7	7	2025-02-28	2025-04-26	3	2	907	Завершен
8	8	2025-03-31	2025-04-27	19	3	908	Новый
9	9	2025-04-02	2025-04-28	5	4	909	Новый
10	10	2025-04-03	2025-04-29	19	4	910	Новый
\.


--
-- Data for Name: pickup_points; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pickup_points (id, address) FROM stdin;
1	420151, г. Лесной, ул. Вишневая, 32
2	125061, г. Лесной, ул. Подгорная, 8
3	630370, г. Лесной, ул. Шоссейная, 24
4	400562, г. Лесной, ул. Зеленая, 32
5	614510, г. Лесной, ул. Маяковского, 47
6	410542, г. Лесной, ул. Светлая, 46
7	620839, г. Лесной, ул. Цветочная, 8
8	443890, г. Лесной, ул. Коммунистическая, 1
9	603379, г. Лесной, ул. Спортивная, 46
10	603721, г. Лесной, ул. Гоголя, 41
11	410172, г. Лесной, ул. Северная, 13
12	614611, г. Лесной, ул. Молодежная, 50
13	454311, г.Лесной, ул. Новая, 19
14	660007, г.Лесной, ул. Октябрьская, 19
15	603036, г. Лесной, ул. Садовая, 4
16	394060, г.Лесной, ул. Фрунзе, 43
17	410661, г. Лесной, ул. Школьная, 50
18	625590, г. Лесной, ул. Коммунистическая, 20
19	625683, г. Лесной, ул. 8 Марта
20	450983, г.Лесной, ул. Комсомольская, 26
21	394782, г. Лесной, ул. Чехова, 3
22	603002, г. Лесной, ул. Дзержинского, 28
23	450558, г. Лесной, ул. Набережная, 30
24	344288, г. Лесной, ул. Чехова, 1
25	614164, г.Лесной,  ул. Степная, 30
26	394242, г. Лесной, ул. Коммунистическая, 43
27	660540, г. Лесной, ул. Солнечная, 25
28	125837, г. Лесной, ул. Шоссейная, 40
29	125703, г. Лесной, ул. Партизанская, 49
30	625283, г. Лесной, ул. Победы, 46
31	614753, г. Лесной, ул. Полевая, 35
32	426030, г. Лесной, ул. Маяковского, 44
33	450375, г. Лесной ул. Клубная, 44
34	625560, г. Лесной, ул. Некрасова, 12
35	630201, г. Лесной, ул. Комсомольская, 17
36	190949, г. Лесной, ул. Мичурина, 26
\.


--
-- Data for Name: product_extras; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_extras (product_id, extra_product_id) FROM stdin;
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, article, name, unit, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) FROM stdin;
1	А112Т4	Ботинки	шт.	4990.00	1	1	1	3	6	Женские Ботинки демисезонные kari	1.jpg
2	F635R4	Ботинки	шт.	3244.00	2	2	1	2	13	Ботинки Marco Tozzi женские демисезонные, размер 39, цвет бежевый	2.jpg
3	H782T5	Туфли	шт.	4499.00	1	1	2	4	5	Туфли kari мужские классика MYZ21AW-450A, размер 43, цвет: черный	3.jpg
4	G783F5	Ботинки	шт.	5900.00	1	3	2	2	8	Мужские ботинки Рос-Обувь кожаные с натуральным мехом	4.jpg
5	J384T6	Ботинки	шт.	3800.00	2	4	2	2	16	B3430/14 Полуботинки мужские Rieker	5.jpg
6	D572U8	Кроссовки	шт.	4100.00	2	3	2	3	6	129615-4 Кроссовки мужские	6.jpg
7	F572H7	Туфли	шт.	2700.00	1	2	1	2	14	Туфли Marco Tozzi женские летние, размер 39, цвет черный	7.jpg
8	D329H3	Полуботинки	шт.	1890.00	2	5	1	4	4	Полуботинки Alessio Nesca женские 3-30797-47, размер 37, цвет: бордовый	8.jpg
9	B320R5	Туфли	шт.	4300.00	1	4	1	2	6	Туфли Rieker женские демисезонные, размер 41, цвет коричневый	9.jpg
10	G432E4	Туфли	шт.	2800.00	1	1	1	3	15	Туфли kari женские TR-YR-413017, размер 37, цвет: черный	10.jpg
11	S213E3	Полуботинки	шт.	2156.00	2	6	2	3	6	407700/01-01 Полуботинки мужские CROSBY	\N
12	E482R4	Полуботинки	шт.	1800.00	1	1	1	2	14	Полуботинки kari женские MYZ20S-149, размер 41, цвет: черный	\N
13	S634B5	Кеды	шт.	5500.00	2	6	2	3	6	Кеды Caprice мужские демисезонные, размер 42, цвет черный	\N
14	K345R4	Полуботинки	шт.	2100.00	2	6	2	2	3	407700/01-02 Полуботинки мужские CROSBY	\N
15	O754F4	Туфли	шт.	5400.00	2	4	1	4	18	Туфли женские демисезонные Rieker артикул 55073-68/37	\N
16	G531F4	Ботинки	шт.	6600.00	1	1	1	2	9	Ботинки женские зимние ROMER арт. 893167-01 Черный	\N
17	J542F5	Тапочки	шт.	500.00	1	1	2	3	12	Тапочки мужские Арт.70701-55-67син р.41	\N
18	B431R5	Ботинки	шт.	2700.00	2	4	2	2	5	Мужские кожаные ботинки/мужские ботинки	\N
19	P764G4	Туфли	шт.	6800.00	1	6	1	3	15	Туфли женские, ARGO, размер 38	\N
20	C436G5	Ботинки	шт.	10200.00	1	5	1	2	9	Ботинки женские, ARGO, размер 40	\N
21	F427R5	Ботинки	шт.	11800.00	2	4	1	4	11	Ботинки на молнии с декоративной пряжкой FRAU	\N
22	N457T5	Полуботинки	шт.	4600.00	1	6	1	3	13	Полуботинки Ботинки черные зимние, мех	\N
23	D364R4	Туфли	шт.	12400.00	1	1	1	2	5	Туфли Luiza Belly женские Kate-lazo черные из натуральной замши	\N
24	S326R5	Тапочки	шт.	9900.00	2	6	2	3	15	Мужские кожаные тапочки "Профиль С.Дали"	\N
25	L754R4	Полуботинки	шт.	1700.00	1	1	1	2	7	Полуботинки kari женские WB2020SS-26, размер 38, цвет: черный	\N
26	M542T5	Кроссовки	шт.	2800.00	2	4	2	5	3	Кроссовки мужские TOFA	\N
27	D268G5	Туфли	шт.	4399.00	2	4	1	3	12	Туфли Rieker женские демисезонные, размер 36, цвет коричневый	\N
28	T324F5	Сапоги	шт.	4699.00	1	6	1	2	5	Сапоги замша Цвет: синий	\N
29	K358H6	Тапочки	шт.	599.00	1	4	2	3	2	Тапочки мужские син р.41	\N
30	H535R5	Ботинки	шт.	2300.00	2	4	1	2	7	Женские Ботинки демисезонные	\N
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, name) FROM stdin;
1	Администратор
2	Менеджер
3	Авторизированный клиент
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.suppliers (id, name) FROM stdin;
1	Kari
2	Обувь для вас
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, full_name, login, password_hash, role_id) FROM stdin;
1	Никифорова Весения Николаевна	94d5ous@gmail.com	$2b$10$3A7oqTLvIBWxX5YygwQa/eLpe3Gd0UVclQIejMZw4t0E0OQwhdfVq	1
2	Сазонов Руслан Германович	uth4iz@mail.com	$2b$10$ehg0NvnjJzZnsx08kHvy4edMWfc3UtsFnHGJRVz6fw8QCRscTRwS.	1
3	Одинцов Серафим Артёмович	yzls62@outlook.com	$2b$10$aYJqYoTuxMkywUbLKZdQLu2XSwyhxN7WuF4k/ujDqEjv0LJJTaSKG	1
4	Степанов Михаил Артёмович	1diph5e@tutanota.com	$2b$10$wht0cu2YgtE4Vms6GxNUVebtuWnhH2Wf6lRDgt2hFxTZKxe9/kBwm	2
5	Ворсин Петр Евгеньевич	tjde7c@yahoo.com	$2b$10$Eeck0cRvzLfaz/3RIXUR4eo7TyQYSmTOlI7Fc.DoPbLTeOIwf1P0C	2
6	Старикова Елена Павловна	wpmrc3do@tutanota.com	$2b$10$4PXQ/uGNJC8rGbndohVNiuTQGB3nNzTakX2.U/noZjuiZEw6usND2	2
7	Михайлюк Анна Вячеславовна	5d4zbu@tutanota.com	$2b$10$vejprEFTgXb6kKUgthDIoe4O3rZpOdBgDX3gPQ2hfu2hh5QuRsWi2	3
8	Ситдикова Елена Анатольевна	ptec8ym@yahoo.com	$2b$10$WuN9JuAQvJ6/ZUd/MahTZ.huSTP.dGYVQgxh7e3riWQ34Wxbza08C	3
9	Ворсин Петр Евгеньевич	1qz4kw@mail.com	$2b$10$EfV2XykTb7JoAFHtI7eLlee9rxvya5Jg0ZmEnTNfQR/9FG8owzCya	3
10	Старикова Елена Павловна	4np6se@mail.com	$2b$10$2zOaeG2vxTJGvkUwvoBqBuhvkHaqN9Xb3ITMJZLEcTFKBA3oQGNfu	3
\.


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categories_id_seq', 2, true);


--
-- Name: manufacturers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.manufacturers_id_seq', 6, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 20, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_id_seq', 10, true);


--
-- Name: pickup_points_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pickup_points_id_seq', 36, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 30, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- Name: suppliers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.suppliers_id_seq', 2, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 10, true);


--
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: manufacturers manufacturers_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.manufacturers
    ADD CONSTRAINT manufacturers_name_key UNIQUE (name);


--
-- Name: manufacturers manufacturers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.manufacturers
    ADD CONSTRAINT manufacturers_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_order_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_product_id_key UNIQUE (order_id, product_id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_order_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key UNIQUE (order_number);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: pickup_points pickup_points_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pickup_points
    ADD CONSTRAINT pickup_points_pkey PRIMARY KEY (id);


--
-- Name: product_extras product_extras_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_extras
    ADD CONSTRAINT product_extras_pkey PRIMARY KEY (product_id, extra_product_id);


--
-- Name: products products_article_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_article_key UNIQUE (article);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_name_key UNIQUE (name);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: users users_login_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_login_key UNIQUE (login);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: orders orders_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.users(id);


--
-- Name: orders orders_pickup_point_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pickup_point_id_fkey FOREIGN KEY (pickup_point_id) REFERENCES public.pickup_points(id);


--
-- Name: product_extras product_extras_extra_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_extras
    ADD CONSTRAINT product_extras_extra_product_id_fkey FOREIGN KEY (extra_product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_extras product_extras_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_extras
    ADD CONSTRAINT product_extras_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: products products_manufacturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_manufacturer_id_fkey FOREIGN KEY (manufacturer_id) REFERENCES public.manufacturers(id);


--
-- Name: products products_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- PostgreSQL database dump complete
--

\unrestrict rrKOU4HIG1RqnNNrE19X77r7oBD85frc2gh2qf4gYHEu9BDwEWLWDXEtybnavob

