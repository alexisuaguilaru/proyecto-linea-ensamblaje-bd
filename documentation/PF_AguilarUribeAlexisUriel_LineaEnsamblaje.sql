--------------------
-- PROYECTO DE BASE DE DATOS AVANZADAS
-- ELABORADO POR: Aguilar Uribe Alexis Uriel
-- Linea de Ensamblaje
--------------------

--------------------
-- NOTAS SOBRE DOCKER
--  Todas las siguientes instrucciones se ejecutan como `root@localhost`. 
--  Por defecto, el hostname para root es `%`, el cual se debe definir como `localhost` con una variable de ambiente.
--  De igual forma, se tiene que definir el hostname para el usuario que se crea desde las variables de ambiente para evitar que sea `%`.
--------------------


--------------------
-- ETAPA 01: Esquema (DDL) de la Base de Datos.
--  Creación de la base de datos (DB)
--  Definición de las tablas y relaciones en la DB
--------------------

-- -- Creación y conexión inicial a la base de datos del proyecto (`LineaEnsamblaje`)
CREATE OR REPLACE DATABASE LineaEnsamblaje CHARACTER SET = utf8;
USE LineaEnsamblaje;

-- -- Definición de las diferentes tablas y relaciones presentadas en el diagrama lógico-relacional
-- -- Adicional a los campos que se muestran en el DLR, también se añaden restricciones (checks) sobre los valores que se ingresan
CREATE TABLE IF NOT EXISTS Proveedores (
    id_proveedor INT PRIMARY KEY CHECK (0 < id_proveedor),
    nombre VARCHAR(256) NOT NULL,
    categorias TEXT NOT NULL CHECK(categorias REGEXP '[A-Za-z,\s]+')
);

CREATE TABLE IF NOT EXISTS MateriasPrimas (
    id_materia_prima INT PRIMARY KEY,
    id_proveedor INT NOT NULL,
    nombre VARCHAR(256) NOT NULL,
    cantidad INT NOT NULL CHECK(0 <= cantidad),
    CONSTRAINT fk_id_materias_proveedor FOREIGN KEY (id_proveedor) REFERENCES Proveedores(id_proveedor) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Productos (
    id_producto INT PRIMARY KEY,
    nombre VARCHAR(256) NOT NULL,
    descripcion TEXT NOT NULL,
    precio_unidad DECIMAL(10,2) NOT NULL CHECK(0 < precio_unidad),
    cantidad INT NOT NULL CHECK(0 <= cantidad)
);

CREATE TABLE IF NOT EXISTS Requerimientos (
    id_materia_prima INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK(0 <= cantidad),
    CONSTRAINT fk_id_requerimientos_materia_prima FOREIGN KEY (id_materia_prima) REFERENCES MateriasPrimas(id_materia_prima) ON DELETE CASCADE,
    CONSTRAINT fk_id_requerimientos_producto FOREIGN KEY (id_producto) REFERENCES Productos(id_producto) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS EstacionesTrabajo (
    id_estacion_trabajo INT PRIMARY KEY,
    nombre VARCHAR(256) NOT NULL,
    condicion_funcionamiento ENUM('EXCELENTE', 'NORMAL', 'FALLA', 'MANTENIMIENTO') NOT NULL,
    ultimo_mantenimiento DATE NOT NULL,
    tiempo_evaluacion DECIMAL(3,2) NOT NULL CHECK(0 < tiempo_evaluacion)
);

CREATE TABLE IF NOT EXISTS HistorialMantenimientoEstacionesTrabajo(
    id_estacion_trabajo INT NOT NULL,
    fecha_mantenimiento DATE NOT NULL,
    CONSTRAINT fk_id_mantenimiento_estacion_trabajo FOREIGN KEY (id_estacion_trabajo) REFERENCES EstacionesTrabajo(id_estacion_trabajo) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS EtapasProduccion (
    id_producto INT NOT NULL,
    id_estacion_trabajo INT NOT NULL,
    tiempo_completar_operacion DECIMAL(8,4) NOT NULL,
    numero_secuencia INT NOT NULL CHECK(0 < numero_secuencia),
    CONSTRAINT fk_id_etapas_producto FOREIGN KEY (id_producto) REFERENCES Productos(id_producto) ON DELETE CASCADE,
    CONSTRAINT fk_id_etapas_estacion_trabajo FOREIGN KEY (id_estacion_trabajo) REFERENCES EstacionesTrabajo(id_estacion_trabajo) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Ordenes (
    id_orden UUID DEFAULT UUID_v7() PRIMARY KEY,
    fecha_peticion DATE NOT NULL,
    fecha_completada DATE,
    estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA') NOT NULL DEFAULT 'PENDIENTE',
    total DECIMAL(16,2) NOT NULL CHECK(0 < total),
    comprador VARCHAR(256) NOT NULL
);

CREATE TABLE IF NOT EXISTS OrdenesProductos (
    id_orden UUID NOT NULL,
    id_producto INT NOT NULL,
    cantidad_unidades INT NOT NULL CHECK(0 < cantidad_unidades),
    fecha_completada DATE,
    estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA') NOT NULL DEFAULT 'PENDIENTE',
    subtotal DECIMAL(13,2) NOT NULL CHECK(0 < subtotal),
    CONSTRAINT fk_id_ordenes_orden FOREIGN KEY (id_orden) REFERENCES Ordenes(id_orden) ON DELETE CASCADE,
    CONSTRAINT fk_id_ordenes_producto FOREIGN KEY (id_producto) REFERENCES Productos(id_producto) ON DELETE CASCADE
);


--------------------
-- ETAPA 02: Población de tablas (DML) de la Base de Datos.
--  Poblado de las tablas empleando datos generados sintéticamente
--  Los datos fueron generados con `mimesis` principalmente y se auxilio de la IA para definir ciertos valores y categorías
--  El proceso completo en código se encuentra en la carpeta `./data` del proyecto
--------------------

INSERT INTO Proveedores (id_proveedor, nombre, categorias) VALUES 
	(185673, 'Pueblo Mercado', 'hardware,textiles,metal,aislante'),
	(780227, 'Garbina Abeyta', 'hardware,metal,plástico,textiles'),
	(923974, 'Allyce Gracia', 'electrónica,plástico,metal,aislante'),
	(924564, 'Ruben Rascón', 'metal,textiles,hardware,plástico'),
	(483150, 'Dina Kanzaki', 'aislante,electrónica,metal,plástico'),
	(612718, 'Severo Botello', 'textiles,plástico,metal,aislante'),
	(869462, 'Mannie Limón', 'metal,textiles,aislante,plástico'),
	(100754, 'Carmita Ureña', 'aislante,metal,textiles,plástico'),
	(618599, 'Elvira Montaño', 'electrónica,metal,plástico,textiles'),
	(198626, 'Benigna Sánchez', 'metal,aislante,plástico,textiles'),
	(943302, 'Bibiana Echevarría', 'electrónica,metal,aislante,hardware'),
	(886036, 'Amalure Robles', 'plástico,electrónica,textiles,metal'),
	(354194, 'Dolce Muñoz', 'metal,hardware,aislante,plástico'),
	(340702, 'Julian Ocampo', 'metal,plástico,hardware,aislante'),
	(867162, 'Rufo Esquivel', 'metal,aislante,hardware,plástico'),
	(615984, 'Engracia Paz', 'plástico,hardware,electrónica,metal'),
	(525628, 'Quique Barraza', 'aislante,metal,textiles,plástico'),
	(616123, 'Juan Quinta', 'metal,aislante,hardware,textiles'),
	(403978, 'Estevon Raya', 'plástico,aislante,hardware,electrónica'),
	(948905, 'Eneas Carrero', 'plástico,aislante,metal,hardware'),
	(799144, 'Victoro Ponce', 'aislante,hardware,electrónica,textiles'),
	(733497, 'Belle Vélez', 'electrónica,aislante,metal,textiles'),
	(193364, 'Hermosa Tórrez', 'textiles,electrónica,metal,aislante'),
	(914420, 'Teo Valentín', 'textiles,aislante,metal,electrónica'),
	(192178, 'Xalvador Kanzaki', 'aislante,hardware,textiles,plástico'),
	(740846, 'Aldonza Rivas', 'hardware,aislante,metal,electrónica'),
	(261206, 'Damario Tamez', 'textiles,hardware,metal,plástico'),
	(617885, 'Roldan Toledo', 'hardware,plástico,textiles,electrónica'),
	(434763, 'Estephanie Ibarra', 'aislante,metal,hardware,textiles'),
	(474658, 'Mano Macías', 'hardware,metal,textiles,electrónica'),
	(450799, 'Dreena Puga', 'hardware,metal,aislante,electrónica'),
	(722727, 'Ema Yami', 'aislante,plástico,metal,electrónica'),
	(542996, 'Teyo Hernández', 'textiles,metal,hardware,aislante'),
	(714623, 'Abund Tamayo', 'electrónica,textiles,metal,plástico'),
	(497296, 'Clementina Lemus', 'metal,electrónica,hardware,plástico'),
	(393791, 'Silverio Navarrete', 'textiles,metal,aislante,hardware'),
	(367594, 'Cesaro Leyva', 'plástico,textiles,electrónica,aislante'),
	(698997, 'Eli Quiñones', 'hardware,electrónica,metal,plástico'),
	(739969, 'Ramirez Adame', 'hardware,electrónica,metal,plástico'),
	(599411, 'Celesta Pérez', 'textiles,electrónica,aislante,metal'),
	(376356, 'Tauro Paredes', 'plástico,metal,aislante,electrónica'),
	(811436, 'Dalila Sisneros', 'textiles,electrónica,hardware,plástico'),
	(300610, 'Bryssa Jimínez', 'hardware,textiles,plástico,aislante'),
	(763380, 'Alegria Centeno', 'metal,hardware,plástico,textiles'),
	(549861, 'Hernandez Montemayor', 'hardware,textiles,aislante,electrónica'),
	(971469, 'Coleta Escamilla', 'textiles,electrónica,hardware,metal'),
	(241384, 'Criston Holguín', 'metal,aislante,electrónica,textiles'),
	(633413, 'Chrisanne Banda', 'electrónica,hardware,aislante,plástico'),
	(514527, 'Armanda Arce', 'textiles,electrónica,aislante,plástico'),
	(627197, 'Pirro Rael', 'electrónica,plástico,metal,textiles'),
	(513560, 'Teyo Archuleta', 'textiles,electrónica,plástico,hardware'),
	(773792, 'Renaldo Pacheco', 'textiles,aislante,hardware,plástico'),
	(311271, 'Sebastiano Krauel natera', 'electrónica,plástico,hardware,metal'),
	(556544, 'Xalbador Dueñas', 'metal,electrónica,textiles,hardware'),
	(531563, 'Evita Montez', 'aislante,textiles,hardware,plástico'),
	(168861, 'Cesara Karan', 'metal,hardware,electrónica,textiles'),
	(870968, 'Pirro Rosario', 'electrónica,textiles,metal,hardware'),
	(992201, 'Mauricio Barragán', 'hardware,aislante,plástico,electrónica'),
	(313886, 'Adella Nevárez', 'textiles,hardware,metal,electrónica'),
	(697298, 'Teyo Prado', 'aislante,electrónica,plástico,metal'),
	(771840, 'Gustavo Vergara', 'plástico,hardware,aislante,textiles'),
	(828965, 'Ginebra Lucero', 'hardware,aislante,textiles,electrónica'),
	(468069, 'Anunciacion Anguiano', 'hardware,metal,textiles,aislante'),
	(738587, 'Jovian Salas', 'plástico,electrónica,textiles,metal'),
	(569432, 'Romano Dávila', 'plástico,electrónica,hardware,textiles'),
	(109739, 'Mauro Alva', 'electrónica,plástico,aislante,textiles'),
	(785615, 'Camila Villegas', 'electrónica,aislante,textiles,hardware'),
	(174536, 'Evarado Xana', 'electrónica,metal,aislante,hardware'),
	(214274, 'Placido Guajardo', 'metal,hardware,aislante,plástico'),
	(551951, 'Filipa Mateo', 'electrónica,metal,aislante,textiles'),
	(599217, 'Victor Jiménez', 'textiles,hardware,aislante,metal'),
	(162962, 'Galeno Rolón', 'aislante,metal,electrónica,plástico'),
	(331392, 'Montae Granados', 'textiles,aislante,electrónica,plástico'),
	(918133, 'Abel Gastélum', 'aislante,textiles,hardware,metal'),
	(616821, 'Aurkena Heredia', 'hardware,textiles,metal,electrónica'),
	(743103, 'Miguel Marrero', 'electrónica,textiles,hardware,aislante'),
	(755299, 'Reynardo Otero', 'aislante,hardware,electrónica,plástico'),
	(723141, 'Everardo Zamudio', 'aislante,electrónica,plástico,textiles'),
	(967015, 'Fonda Otero', 'plástico,textiles,hardware,electrónica'),
	(218411, 'Cirilo Tórrez', 'electrónica,textiles,hardware,plástico'),
	(307159, 'Franco Jaimes', 'aislante,metal,hardware,textiles'),
	(828178, 'Palben Paredes', 'metal,plástico,aislante,hardware'),
	(227623, 'Heloise Vigil', 'aislante,electrónica,metal,hardware'),
	(629473, 'Marcos Flores', 'hardware,electrónica,aislante,metal'),
	(313332, 'Garbina Armijo', 'electrónica,aislante,metal,plástico'),
	(986404, 'Tohias Benavides', 'electrónica,textiles,hardware,aislante'),
	(583731, 'Brissa Alcaraz', 'textiles,plástico,electrónica,metal'),
	(750147, 'Chavelle Zarate', 'electrónica,plástico,aislante,metal'),
	(887748, 'Xavier Kranz sans', 'plástico,electrónica,aislante,metal'),
	(812180, 'Orland Rivera', 'plástico,aislante,textiles,hardware'),
	(808211, 'Teodoro Gaona', 'plástico,hardware,textiles,electrónica'),
	(949760, 'Nicanor Fajardo', 'electrónica,textiles,aislante,plástico'),
	(561036, 'Marcos Suárez', 'metal,plástico,textiles,electrónica'),
	(362660, 'Alfreda Flórez', 'electrónica,metal,hardware,aislante'),
	(766886, 'Dina Escamilla', 'plástico,hardware,textiles,electrónica'),
	(590140, 'Alfredo Véliz', 'textiles,aislante,metal,hardware'),
	(922695, 'Toli Ayala', 'textiles,aislante,metal,hardware'),
	(718904, 'Rico Zayas', 'electrónica,hardware,textiles,metal'),
	(630451, 'Diega Rocha', 'plástico,metal,aislante,hardware'),
	(983826, 'Adoracion Araña', 'plástico,metal,textiles,aislante');

INSERT INTO MateriasPrimas (id_materia_prima, id_proveedor, nombre, cantidad) VALUES 
	(185673, 943302, 'Policarbonato', 665),
	(923974, 468069, 'Aluminio', 979),
	(924564, 738587, 'Inductor', 375),
	(612718, 590140, 'Polea', 752),
	(100754, 474658, 'Mezclilla (Denim)', 507),
	(198626, 773792, 'Gasa', 824),
	(886036, 698997, 'Diodo', 973),
	(354194, 983826, 'Diodo', 236),
	(867162, 967015, 'MOSFET', 504),
	(525628, 738587, 'Cerámica técnica', 907),
	(616123, 971469, 'Vinilo acústico', 297),
	(948905, 755299, 'Polibutadieno', 683),
	(733497, 743103, 'Acrílico', 906),
	(193364, 393791, 'Guía lineal', 796),
	(192178, 918133, 'Fieltro', 919),
	(740846, 714623, 'Arandela', 158),
	(617885, 307159, 'Algodón', 327),
	(474658, 616123, 'Twill', 343),
	(722727, 513560, 'Fibra de carbono', 433),
	(714623, 513560, 'Pasador', 388),
	(393791, 168861, 'Celuloide', 262),
	(698997, 618599, 'Espárrago', 625),
	(599411, 331392, 'Polietileno', 270),
	(811436, 723141, 'Nailon textil', 972),
	(300610, 780227, 'Malla metálica', 648),
	(549861, 340702, 'Lana', 852),
	(241384, 771840, 'Platina', 521),
	(514527, 434763, 'Gasa', 515),
	(513560, 967015, 'Conector', 659),
	(311271, 740846, 'Relé', 446),
	(531563, 569432, 'Espárrago', 68),
	(870968, 697298, 'Lino', 872),
	(313886, 542996, 'Nomex', 953),
	(697298, 743103, 'Fibra de vidrio textil', 657),
	(828965, 943302, 'Platina', 360),
	(738587, 698997, 'Terciopelo', 967),
	(569432, 100754, 'Fibra de vidrio textil', 10),
	(785615, 923974, 'Display LCD', 73),
	(214274, 918133, 'Tirafondo', 442),
	(599217, 949760, 'Satén', 62),
	(331392, 986404, 'Fibra de vidrio', 799),
	(616821, 733497, 'Tafetán', 629),
	(755299, 300610, 'Caucho', 902),
	(723141, 174536, 'Cordura', 847),
	(218411, 497296, 'Lingote', 203),
	(828178, 718904, 'Resorte', 125),
	(629473, 869462, 'Latón', 209),
	(986404, 918133, 'Poliéster moldeable', 473),
	(750147, 773792, 'Perlita', 770),
	(812180, 612718, 'Silicona', 692),
	(949760, 583731, 'Lingote', 451),
	(362660, 943302, 'Cerámica técnica', 652),
	(590140, 311271, 'Satén', 804),
	(718904, 922695, 'Lingote', 519),
	(983826, 313332, 'Acero', 83),
	(935284, 311271, 'Polietileno', 619),
	(791213, 771840, 'Inductor', 549),
	(163280, 870968, 'Elastómero termoplástico', 881),
	(403150, 992201, 'Silicona', 945),
	(777155, 698997, 'Poliuretano', 616),
	(867506, 468069, 'Ángulo', 801),
	(603739, 616123, 'Potenciómetro', 62),
	(628998, 763380, 'PET', 20),
	(270930, 300610, 'Elastómero termoplástico', 937),
	(701253, 192178, 'Perfil T', 224),
	(851659, 403978, 'Muelle', 597),
	(609074, 870968, 'PET', 681),
	(383756, 618599, 'Lana mineral', 860),
	(278407, 617885, 'Acero inoxidable', 510),
	(452059, 808211, 'Tuerca', 314),
	(650727, 828178, 'Satén', 481),
	(940658, 616123, 'Perfil T', 277),
	(726072, 740846, 'Seda', 898),
	(841123, 799144, 'Caucho', 661),
	(179398, 561036, 'Espárrago', 824),
	(901107, 914420, 'Mica', 270),
	(149345, 583731, 'Poliuretano', 907),
	(115892, 227623, 'Tafetán', 587),
	(535407, 241384, 'Teflón', 411),
	(430130, 434763, 'Viscosa', 41),
	(916827, 630451, 'Titanio', 410),
	(806006, 214274, 'Brida', 79),
	(184778, 241384, 'Latón', 325),
	(533694, 812180, 'Poliamida', 584),
	(608053, 612718, 'Nomex', 770),
	(966367, 307159, 'Níquel', 926),
	(181850, 300610, 'Muelle', 680),
	(106490, 922695, 'Fibra cerámica', 972),
	(533991, 393791, 'Remache', 360),
	(594898, 483150, 'Diodo LED', 99),
	(931434, 531563, 'MOSFET', 455),
	(529182, 561036, 'Arandela', 818),
	(571913, 198626, 'Níquel', 981),
	(686182, 367594, 'Aerogel', 608),
	(520554, 828178, 'Fusible', 299),
	(392562, 434763, 'Perno', 499),
	(988503, 828178, 'Engranaje', 66),
	(247153, 992201, 'Polietileno', 132),
	(454428, 525628, 'Poliuretano', 814),
	(497699, 192178, 'Mica', 343);

INSERT INTO Productos (id_producto, descripcion, precio_unidad, cantidad, nombre) VALUES 
	(185673, 'Ella le compró un perro. ¿Me quieres decir qué es esto.', 648750.98, 490, 'Lámpara LED'),
	(924564, '¿Nada le va bien. Por algo me dice usted eso.', 365464.1, 376, 'Carcasa'),
	(100754, 'A ella le gusta el vino. Ella no es amable con él.', 494625.9, 412, 'Casco'),
	(886036, '¿Dónde está tu hermano. ¿Qué quiere hacer él.', 949874.38, 125, 'Silla'),
	(340702, 'Hay que ir a la escuela. Puedes hacerlo, ¿no.', 731650.42, 208, 'Mesa'),
	(616123, '¿Qué vas a ver. Me gustaría hacer más.', 289967.33, 342, 'Zapatilla'),
	(733497, 'Yo estoy listo, ¿y usted. ¿Qué vas a hacer esta tarde.', 884139.45, 398, 'Mochila'),
	(192178, '¿Has visto mi nuevo coche. Ella lo miró a la cara.', 897418.39, 79, 'Cable USB'),
	(617885, 'Tienes que venir. Puedo ayudar a mi hermano.', 319323.36, 172, 'Conector'),
	(722727, 'No has visto nada. ¿Te gustaría beber algo.', 998782.55, 301, 'Placa base'),
	(497296, 'Él ya no trabaja aquí. Él tiene dos años más que yo.', 280253.29, 293, 'Radiador'),
	(739969, 'No me gusta este tipo de casa. Le gusta leer libros.', 476328.24, 348, 'Tubería'),
	(300610, 'Tienes que hacerlo. Lo hizo para su hermana.', 632685.33, 426, 'Válvula'),
	(241384, 'Él hizo un buen trabajo. Un poco de agua, por favor.', 508752.35, 258, 'Interruptor'),
	(513560, '¿Quién es usted. Quiero mucho más.', 642613.91, 223, 'Enchufe'),
	(531563, 'Quiero dormir un poco más. Voy a comprar ahora.', 65764.73, 436, 'Carrito'),
	(313886, 'No sé por qué no le quiere. El tiempo es dinero.', 930415.92, 329, 'Carpa'),
	(828965, '¿Qué está haciendo él ahora. Él es el hombre de la casa.', 351083.49, 484, 'Colchón'),
	(569432, 'Vive cerca de la escuela. No estoy ni ahí.', 9386.92, 335, 'Almohada'),
	(174536, 'Él está seguro de que vendrá. No te puedo decir nada más.', 109069.69, 244, 'Cojín'),
	(162962, 'Él quiere un coche nuevo. Ella dijo que era feliz.', 220751.4, 253, 'Cortina'),
	(743103, 'No sé dónde está mi reloj. El hombre viejo vive solo.', 624979.53, 305, 'Alfombra'),
	(967015, '¿Le gusta el inglés. Todavía le quiere.', 113014.61, 356, 'Guante'),
	(227623, '¿Qué tengo que hacer. ¿Quieres un té o un café.', 504994.65, 433, 'Mascarilla'),
	(583731, 'Esto no es nada bueno. Eres mejor que yo.', 620067.03, 348, 'Delantal'),
	(808211, 'Estoy de acuerdo con él. No tengo nada que ver con eso.', 931841.33, 415, 'Estuche'),
	(561036, '¿Dónde están todos. Yo no voy a la escuela.', 250567.25, 240, 'Cartera'),
	(922695, 'Él me dijo la verdad. ¿Por qué siempre me haces eso.', 590274.32, 432, 'Cinturón'),
	(184100, 'La vida podría ser un sueño. No tiene muchos amigos.', 796610.12, 338, 'Sombrero'),
	(662099, 'Tengo mucho frío. ¿Qué debo hacer.', 60443.3, 149, 'Chaleco'),
	(777155, '¿Para qué son los amigos. Ya no soy tu profesor.', 601595.52, 401, 'Sudadera'),
	(603739, 'El inglés es difícil, ¿verdad. Me gustaría comer ahora.', 60439.73, 259, 'Chaqueta'),
	(120276, 'Voy a llegar tarde al trabajo. ¿Cómo te va en el trabajo.', 163096.07, 294, 'Pantalón'),
	(328507, 'Nunca he estado mejor. Él tiene otro hijo.', 716867.02, 453, 'Camisa'),
	(609074, 'Ahí viene el tren. ¿Va a comprar el coche.', 664309.76, 430, 'Botella'),
	(278407, 'Habla inglés mejor que yo. Te tengo que decir que no.', 497765.94, 157, 'Termo'),
	(650727, 'Parece que él sabe todo. Lo voy a llamar a la noche.', 469752.58, 139, 'Lonchera'),
	(726072, 'Esta casa es de mi padre. Ni lo sé ni me importa.', 876632.98, 331, 'Contenedor'),
	(179398, 'Se ha ido la luz. ¿Por qué estás todavía aquí.', 803739.71, 135, 'Caja'),
	(149345, '¿Qué será lo más rápido. ¿Qué tan alto es él.', 885509.94, 294, 'Bandeja'),
	(535407, 'Voy a la escuela. ¿Por qué lo hiciste.', 400621.48, 21, 'Cesto'),
	(916827, 'Lo hizo mi hermano. ¿Qué vas a ver.', 400329.16, 40, 'Maceta'),
	(184778, 'Sólo se vive una vez. No puedo ir a casa.', 316936.66, 212, 'Taza'),
	(697399, 'Creo que los puedo ayudar. No puedo hacerlo.', 484568.79, 424, 'Plato'),
	(181850, 'Ella es tan joven como yo. Mi padre se ha hecho mayor.', 664069.96, 486, 'Cubierto'),
	(533991, 'No quiero niños. Parece que no queda dinero.', 351127.34, 50, 'Cuchillo'),
	(931434, '¿Quieres ser mi amigo. Ella estaba muy feliz.', 444311.18, 409, 'Tijera'),
	(571913, 'A ver si entiendo bien. Él vive con su madre.', 957122.02, 287, 'Alicates'),
	(722070, 'No estoy ni ahí. Ella no está aquí.', 401131.49, 143, 'Destornillador'),
	(610090, 'No sé si puedo hacerlo. Él vive junto a mi casa.', 882318.64, 434, 'Taladro');

INSERT INTO Requerimientos (id_materia_prima, cantidad, id_producto) VALUES 
	(867162, 2, 185673),
	(535407, 15, 185673),
	(535407, 15, 185673),
	(750147, 10, 185673),
	(185673, 1, 185673),
	(525628, 2, 185673),
	(179398, 15, 185673),
	(181850, 17, 185673),
	(599411, 5, 185673),
	(812180, 10, 185673),
	(533991, 17, 185673),
	(513560, 6, 185673),
	(609074, 13, 185673),
	(533991, 17, 185673),
	(115892, 15, 185673),
	(867162, 2, 185673),
	(603739, 12, 185673),
	(812180, 10, 185673),
	(738587, 7, 185673),
	(594898, 18, 185673),
	(497699, 19, 924564),
	(454428, 19, 924564),
	(785615, 8, 924564),
	(549861, 5, 924564),
	(603739, 12, 924564),
	(241384, 6, 924564),
	(520554, 19, 924564),
	(270930, 13, 924564),
	(533694, 16, 924564),
	(949760, 10, 924564),
	(949760, 10, 924564),
	(701253, 13, 924564),
	(723141, 9, 924564),
	(886036, 2, 924564),
	(966367, 17, 924564),
	(686182, 18, 924564),
	(701253, 13, 924564),
	(738587, 7, 924564),
	(520554, 18, 924564),
	(218411, 9, 924564),
	(247153, 19, 100754),
	(354194, 2, 100754),
	(723141, 9, 100754),
	(886036, 2, 100754),
	(535407, 15, 100754),
	(603739, 12, 100754),
	(106490, 17, 100754),
	(184778, 16, 100754),
	(714623, 4, 100754),
	(733497, 3, 100754),
	(393791, 4, 100754),
	(629473, 9, 100754),
	(901107, 15, 100754),
	(383756, 13, 100754),
	(392562, 19, 100754),
	(806006, 16, 100754),
	(549861, 5, 100754),
	(629473, 9, 100754),
	(777155, 12, 100754),
	(608053, 17, 100754),
	(430130, 16, 886036),
	(851659, 13, 886036),
	(886036, 2, 886036),
	(513560, 6, 886036),
	(701253, 13, 886036),
	(841123, 14, 886036),
	(750147, 10, 886036),
	(454428, 19, 886036),
	(923974, 1, 886036),
	(529182, 18, 886036),
	(698997, 5, 886036),
	(403150, 12, 886036),
	(750147, 10, 886036),
	(514527, 6, 886036),
	(474658, 4, 886036),
	(697298, 7, 886036),
	(590140, 10, 886036),
	(916827, 16, 886036),
	(106490, 17, 886036),
	(106490, 17, 886036),
	(701253, 13, 340702),
	(916827, 16, 340702),
	(241384, 6, 340702),
	(533991, 17, 340702),
	(163280, 11, 340702),
	(331392, 8, 340702),
	(612718, 1, 340702),
	(331392, 8, 340702),
	(354194, 2, 340702),
	(870968, 7, 340702),
	(616821, 8, 340702),
	(750147, 10, 340702),
	(184778, 16, 340702),
	(354194, 2, 340702),
	(185673, 1, 340702),
	(497699, 19, 340702),
	(738587, 7, 340702),
	(525628, 2, 340702),
	(218411, 9, 340702),
	(497699, 19, 340702),
	(828178, 9, 616123),
	(533991, 17, 616123),
	(777155, 12, 616123),
	(311271, 6, 616123),
	(750147, 10, 616123),
	(594898, 17, 616123),
	(886036, 2, 616123),
	(733497, 3, 616123),
	(430130, 16, 616123),
	(697298, 7, 616123),
	(184778, 16, 616123),
	(100754, 1, 616123),
	(241384, 6, 616123),
	(806006, 16, 616123),
	(529182, 18, 616123),
	(851659, 13, 616123),
	(608053, 17, 616123),
	(698997, 5, 616123),
	(841123, 15, 616123),
	(100754, 1, 616123),
	(594898, 18, 733497),
	(270930, 13, 733497),
	(149345, 15, 733497),
	(750147, 10, 733497),
	(916827, 16, 733497),
	(393791, 4, 733497),
	(383756, 13, 733497),
	(571913, 18, 733497),
	(392562, 19, 733497),
	(531563, 6, 733497),
	(686182, 18, 733497),
	(966367, 17, 733497),
	(529182, 18, 733497),
	(513560, 6, 733497),
	(214274, 8, 733497),
	(452059, 14, 733497),
	(812180, 10, 733497),
	(569432, 7, 733497),
	(311271, 6, 733497),
	(599411, 5, 733497),
	(590140, 10, 192178),
	(924564, 1, 192178),
	(886036, 2, 192178),
	(569432, 7, 192178),
	(452059, 14, 192178),
	(100754, 1, 192178),
	(184778, 16, 192178),
	(628998, 12, 192178),
	(313886, 7, 192178),
	(603739, 12, 192178),
	(241384, 6, 192178),
	(901107, 15, 192178),
	(608053, 17, 192178),
	(533991, 17, 192178),
	(714623, 4, 192178),
	(612718, 1, 192178),
	(755299, 9, 192178),
	(718904, 11, 192178),
	(184778, 16, 192178),
	(726072, 14, 192178),
	(354194, 2, 617885),
	(924564, 1, 617885),
	(686182, 18, 617885),
	(531563, 6, 617885),
	(841123, 15, 617885),
	(599411, 5, 617885),
	(722727, 4, 617885),
	(533991, 17, 617885),
	(828178, 9, 617885),
	(738587, 7, 617885),
	(733497, 3, 617885),
	(514527, 6, 617885),
	(513560, 6, 617885),
	(791213, 11, 617885),
	(718904, 11, 617885),
	(599411, 5, 617885),
	(811436, 5, 617885),
	(811436, 5, 617885),
	(923974, 1, 617885),
	(452059, 14, 617885),
	(828965, 7, 722727),
	(923974, 1, 722727),
	(723141, 9, 722727),
	(733497, 3, 722727),
	(851659, 13, 722727),
	(241384, 6, 722727),
	(916827, 16, 722727),
	(594898, 18, 722727),
	(916827, 16, 722727),
	(608053, 17, 722727),
	(806006, 16, 722727),
	(948905, 3, 722727),
	(514527, 6, 722727),
	(603739, 12, 722727),
	(870968, 7, 722727),
	(628998, 12, 722727),
	(733497, 3, 722727),
	(520554, 18, 722727),
	(497699, 19, 722727),
	(841123, 14, 722727),
	(924564, 1, 497296),
	(533991, 17, 497296),
	(520554, 18, 497296),
	(106490, 17, 497296),
	(650727, 14, 497296),
	(841123, 14, 497296),
	(115892, 15, 497296),
	(988503, 19, 497296),
	(594898, 17, 497296),
	(916827, 16, 497296),
	(750147, 10, 497296),
	(851659, 13, 497296),
	(733497, 3, 497296),
	(430130, 16, 497296),
	(777155, 12, 497296),
	(193364, 3, 497296),
	(949760, 10, 497296),
	(948905, 3, 497296),
	(247153, 19, 497296),
	(599411, 5, 497296),
	(163280, 11, 739969),
	(935284, 11, 739969),
	(949760, 10, 739969),
	(935284, 11, 739969),
	(313886, 7, 739969),
	(594898, 18, 739969),
	(629473, 9, 739969),
	(714623, 4, 739969),
	(867162, 2, 739969),
	(100754, 1, 739969),
	(886036, 2, 739969),
	(497699, 19, 739969),
	(452059, 14, 739969),
	(599217, 8, 739969),
	(949760, 10, 739969),
	(454428, 19, 739969),
	(923974, 1, 739969),
	(198626, 2, 739969),
	(986404, 10, 739969),
	(513560, 6, 739969),
	(533694, 16, 300610),
	(590140, 11, 300610),
	(599411, 5, 300610),
	(628998, 12, 300610),
	(100754, 1, 300610),
	(198626, 2, 300610),
	(313886, 7, 300610),
	(603739, 12, 300610),
	(870968, 7, 300610),
	(594898, 17, 300610),
	(594898, 17, 300610),
	(791213, 11, 300610),
	(612718, 1, 300610),
	(966367, 17, 300610),
	(924564, 1, 300610),
	(193364, 3, 300610),
	(686182, 18, 300610),
	(533991, 17, 300610),
	(608053, 17, 300610),
	(806006, 16, 300610),
	(181850, 17, 241384),
	(106490, 17, 241384),
	(841123, 15, 241384),
	(430130, 16, 241384),
	(738587, 7, 241384),
	(311271, 6, 241384),
	(599217, 8, 241384),
	(785615, 8, 241384),
	(270930, 13, 241384),
	(454428, 19, 241384),
	(331392, 8, 241384),
	(723141, 9, 241384),
	(393791, 4, 241384),
	(701253, 13, 241384),
	(628998, 12, 241384),
	(149345, 15, 241384),
	(612718, 1, 241384),
	(392562, 19, 241384),
	(806006, 16, 241384),
	(184778, 16, 241384),
	(181850, 17, 513560),
	(931434, 18, 513560),
	(867506, 12, 513560),
	(214274, 8, 513560),
	(599411, 5, 513560),
	(571913, 18, 513560),
	(198626, 2, 513560),
	(697298, 7, 513560),
	(313886, 7, 513560),
	(452059, 14, 513560),
	(497699, 19, 513560),
	(901107, 15, 513560),
	(698997, 5, 513560),
	(300610, 5, 513560),
	(270930, 13, 513560),
	(535407, 15, 513560),
	(599411, 5, 513560),
	(650727, 14, 513560),
	(718904, 11, 513560),
	(454428, 19, 513560),
	(181850, 17, 531563),
	(966367, 17, 531563),
	(185673, 1, 531563),
	(533991, 17, 531563),
	(740846, 3, 531563),
	(931434, 18, 531563),
	(149345, 15, 531563),
	(988503, 19, 531563),
	(828178, 9, 531563),
	(750147, 10, 531563),
	(520554, 18, 531563),
	(300610, 5, 531563),
	(106490, 17, 531563),
	(525628, 2, 531563),
	(525628, 2, 531563),
	(311271, 6, 531563),
	(983826, 11, 531563),
	(430130, 16, 531563),
	(192178, 3, 531563),
	(454428, 19, 531563),
	(452059, 14, 313886),
	(916827, 16, 313886),
	(609074, 13, 313886),
	(940658, 14, 313886),
	(181850, 17, 313886),
	(529182, 18, 313886),
	(100754, 1, 313886),
	(931434, 18, 313886),
	(686182, 18, 313886),
	(184778, 16, 313886),
	(686182, 18, 313886),
	(755299, 9, 313886),
	(940658, 14, 313886),
	(988503, 19, 313886),
	(841123, 15, 313886),
	(549861, 5, 313886),
	(603739, 12, 313886),
	(599411, 5, 313886),
	(454428, 19, 313886),
	(714623, 4, 313886),
	(698997, 5, 828965),
	(616821, 8, 828965),
	(923974, 1, 828965),
	(616123, 3, 828965),
	(383756, 13, 828965),
	(270930, 13, 828965),
	(184778, 16, 828965),
	(514527, 6, 828965),
	(241384, 6, 828965),
	(403150, 12, 828965),
	(811436, 5, 828965),
	(454428, 19, 828965),
	(247153, 19, 828965),
	(529182, 18, 828965),
	(403150, 12, 828965),
	(722727, 4, 828965),
	(214274, 8, 828965),
	(354194, 2, 828965),
	(714623, 4, 828965),
	(851659, 13, 828965),
	(867506, 12, 569432),
	(247153, 19, 569432),
	(313886, 7, 569432),
	(313886, 7, 569432),
	(603739, 12, 569432),
	(513560, 6, 569432),
	(270930, 13, 569432),
	(940658, 14, 569432),
	(452059, 14, 569432),
	(629473, 9, 569432),
	(650727, 14, 569432),
	(870968, 6, 569432),
	(851659, 13, 569432),
	(184778, 16, 569432),
	(935284, 11, 569432),
	(612718, 1, 569432),
	(916827, 16, 569432),
	(452059, 14, 569432),
	(149345, 15, 569432),
	(988503, 19, 569432),
	(599411, 5, 174536),
	(806006, 16, 174536),
	(529182, 18, 174536),
	(533694, 16, 174536),
	(785615, 8, 174536),
	(723141, 9, 174536),
	(452059, 14, 174536),
	(935284, 11, 174536),
	(106490, 17, 174536),
	(514527, 6, 174536),
	(571913, 18, 174536),
	(714623, 4, 174536),
	(617885, 4, 174536),
	(452059, 14, 174536),
	(106490, 17, 174536),
	(192178, 3, 174536),
	(300610, 5, 174536),
	(983826, 11, 174536),
	(599411, 5, 174536),
	(603739, 12, 174536),
	(828178, 9, 162962),
	(185673, 1, 162962),
	(403150, 12, 162962),
	(733497, 3, 162962),
	(733497, 3, 162962),
	(571913, 18, 162962),
	(616821, 8, 162962),
	(193364, 3, 162962),
	(214274, 8, 162962),
	(569432, 7, 162962),
	(948905, 3, 162962),
	(629473, 9, 162962),
	(986404, 9, 162962),
	(983826, 11, 162962),
	(806006, 16, 162962),
	(791213, 11, 162962),
	(806006, 16, 162962),
	(812180, 10, 162962),
	(686182, 18, 162962),
	(616821, 8, 162962),
	(650727, 14, 743103),
	(594898, 18, 743103),
	(983826, 11, 743103),
	(714623, 4, 743103),
	(452059, 14, 743103),
	(193364, 3, 743103),
	(497699, 19, 743103),
	(278407, 14, 743103),
	(531563, 6, 743103),
	(362660, 10, 743103),
	(497699, 19, 743103),
	(718904, 11, 743103),
	(594898, 17, 743103),
	(697298, 7, 743103),
	(629473, 9, 743103),
	(533694, 16, 743103),
	(278407, 13, 743103),
	(867506, 12, 743103),
	(924564, 1, 743103),
	(923974, 1, 743103),
	(740846, 3, 967015),
	(726072, 14, 967015),
	(924564, 1, 967015),
	(828178, 9, 967015),
	(785615, 8, 967015),
	(886036, 2, 967015),
	(193364, 3, 967015),
	(608053, 16, 967015),
	(697298, 7, 967015),
	(525628, 2, 967015),
	(738587, 7, 967015),
	(983826, 11, 967015),
	(362660, 10, 967015),
	(497699, 19, 967015),
	(698997, 5, 967015),
	(777155, 12, 967015),
	(714623, 4, 967015),
	(948905, 3, 967015),
	(785615, 8, 967015),
	(181850, 17, 967015),
	(599217, 8, 227623),
	(513560, 6, 227623),
	(812180, 10, 227623),
	(616821, 8, 227623),
	(609074, 13, 227623),
	(983826, 11, 227623),
	(811436, 5, 227623),
	(738587, 7, 227623),
	(278407, 14, 227623),
	(867162, 2, 227623),
	(106490, 17, 227623),
	(513560, 6, 227623),
	(599411, 5, 227623),
	(867162, 2, 227623),
	(184778, 16, 227623),
	(513560, 6, 227623),
	(628998, 12, 227623),
	(916827, 16, 227623),
	(100754, 1, 227623),
	(812180, 10, 227623),
	(828965, 7, 583731),
	(474658, 4, 583731),
	(270930, 13, 583731),
	(901107, 15, 583731),
	(520554, 19, 583731),
	(608053, 16, 583731),
	(300610, 5, 583731),
	(924564, 1, 583731),
	(179398, 15, 583731),
	(198626, 2, 583731),
	(193364, 3, 583731),
	(106490, 17, 583731),
	(629473, 9, 583731),
	(811436, 5, 583731),
	(354194, 2, 583731),
	(733497, 3, 583731),
	(454428, 19, 583731),
	(718904, 11, 583731),
	(181850, 17, 583731),
	(901107, 15, 583731),
	(525628, 2, 808211),
	(983826, 11, 808211),
	(923974, 1, 808211),
	(214274, 8, 808211),
	(241384, 6, 808211),
	(452059, 14, 808211),
	(383756, 13, 808211),
	(841123, 15, 808211),
	(184778, 16, 808211),
	(986404, 10, 808211),
	(115892, 15, 808211),
	(948905, 3, 808211),
	(525628, 2, 808211),
	(901107, 15, 808211),
	(403150, 12, 808211),
	(100754, 1, 808211),
	(331392, 8, 808211),
	(513560, 6, 808211),
	(214274, 8, 808211),
	(549861, 5, 808211),
	(686182, 18, 561036),
	(750147, 10, 561036),
	(520554, 18, 561036),
	(198626, 2, 561036),
	(986404, 10, 561036),
	(520554, 18, 561036),
	(599411, 5, 561036),
	(698997, 5, 561036),
	(393791, 4, 561036),
	(949760, 10, 561036),
	(603739, 12, 561036),
	(331392, 8, 561036),
	(115892, 15, 561036),
	(612718, 1, 561036),
	(785615, 8, 561036),
	(966367, 17, 561036),
	(599411, 5, 561036),
	(247153, 19, 561036),
	(733497, 3, 561036),
	(931434, 18, 561036),
	(311271, 6, 922695),
	(311271, 6, 922695),
	(870968, 6, 922695),
	(474658, 4, 922695),
	(184778, 16, 922695),
	(806006, 16, 922695),
	(311271, 6, 922695),
	(785615, 8, 922695),
	(811436, 5, 922695),
	(533694, 16, 922695),
	(924564, 1, 922695),
	(828965, 7, 922695),
	(870968, 7, 922695),
	(218411, 9, 922695),
	(791213, 11, 922695),
	(867506, 12, 922695),
	(533991, 17, 922695),
	(750147, 10, 922695),
	(192178, 3, 922695),
	(531563, 6, 922695),
	(590140, 11, 184100),
	(525628, 2, 184100),
	(616821, 8, 184100),
	(612718, 1, 184100),
	(497699, 19, 184100),
	(811436, 5, 184100),
	(629473, 9, 184100),
	(525628, 2, 184100),
	(948905, 3, 184100),
	(354194, 2, 184100),
	(948905, 3, 184100),
	(531563, 6, 184100),
	(193364, 3, 184100),
	(278407, 14, 184100),
	(214274, 8, 184100),
	(533991, 17, 184100),
	(726072, 14, 184100),
	(901107, 15, 184100),
	(901107, 15, 184100),
	(497699, 19, 184100),
	(535407, 15, 662099),
	(916827, 16, 662099),
	(106490, 17, 662099),
	(106490, 17, 662099),
	(617885, 4, 662099),
	(278407, 14, 662099),
	(608053, 17, 662099),
	(529182, 18, 662099),
	(701253, 13, 662099),
	(278407, 13, 662099),
	(988503, 19, 662099),
	(867506, 12, 662099),
	(841123, 15, 662099),
	(313886, 7, 662099),
	(533991, 17, 662099),
	(851659, 13, 662099),
	(718904, 11, 662099),
	(867506, 12, 662099),
	(497699, 19, 662099),
	(392562, 19, 662099),
	(181850, 17, 777155),
	(791213, 11, 777155),
	(514527, 6, 777155),
	(192178, 3, 777155),
	(571913, 18, 777155),
	(733497, 3, 777155),
	(851659, 13, 777155),
	(513560, 6, 777155),
	(686182, 18, 777155),
	(454428, 19, 777155),
	(454428, 19, 777155),
	(718904, 11, 777155),
	(867162, 2, 777155),
	(988503, 19, 777155),
	(948905, 3, 777155),
	(354194, 2, 777155),
	(988503, 19, 777155),
	(697298, 7, 777155),
	(198626, 1, 777155),
	(828965, 7, 777155),
	(520554, 19, 603739),
	(533991, 17, 603739),
	(931434, 18, 603739),
	(452059, 14, 603739),
	(520554, 19, 603739),
	(599217, 8, 603739),
	(916827, 16, 603739),
	(590140, 10, 603739),
	(514527, 6, 603739),
	(513560, 6, 603739),
	(924564, 1, 603739),
	(300610, 5, 603739),
	(828178, 9, 603739),
	(599217, 8, 603739),
	(701253, 13, 603739),
	(697298, 7, 603739),
	(718904, 11, 603739),
	(311271, 6, 603739),
	(603739, 12, 603739),
	(986404, 10, 603739),
	(949760, 10, 120276),
	(100754, 1, 120276),
	(247153, 19, 120276),
	(393791, 4, 120276),
	(599411, 5, 120276),
	(278407, 14, 120276),
	(851659, 13, 120276),
	(531563, 6, 120276),
	(525628, 2, 120276),
	(923974, 1, 120276),
	(569432, 7, 120276),
	(474658, 4, 120276),
	(616821, 8, 120276),
	(612718, 1, 120276),
	(698997, 5, 120276),
	(311271, 6, 120276),
	(218411, 9, 120276),
	(278407, 14, 120276),
	(988503, 19, 120276),
	(149345, 15, 120276),
	(722727, 4, 328507),
	(192178, 3, 328507),
	(218411, 9, 328507),
	(430130, 16, 328507),
	(740846, 3, 328507),
	(612718, 1, 328507),
	(701253, 13, 328507),
	(740846, 4, 328507),
	(616123, 2, 328507),
	(608053, 16, 328507),
	(650727, 14, 328507),
	(701253, 13, 328507),
	(533991, 17, 328507),
	(986404, 10, 328507),
	(354194, 2, 328507),
	(806006, 16, 328507),
	(777155, 12, 328507),
	(609074, 13, 328507),
	(311271, 6, 328507),
	(192178, 3, 328507),
	(535407, 15, 609074),
	(726072, 14, 609074),
	(722727, 4, 609074),
	(525628, 2, 609074),
	(179398, 15, 609074),
	(354194, 2, 609074),
	(533694, 16, 609074),
	(594898, 17, 609074),
	(599217, 8, 609074),
	(452059, 14, 609074),
	(603739, 12, 609074),
	(454428, 19, 609074),
	(650727, 14, 609074),
	(529182, 18, 609074),
	(828178, 9, 609074),
	(916827, 16, 609074),
	(474658, 4, 609074),
	(185673, 1, 609074),
	(569432, 7, 609074),
	(718904, 11, 609074),
	(362660, 10, 278407),
	(931434, 18, 278407),
	(616123, 3, 278407),
	(383756, 13, 278407),
	(609074, 13, 278407),
	(986404, 10, 278407),
	(185673, 1, 278407),
	(311271, 6, 278407),
	(218411, 9, 278407),
	(278407, 14, 278407),
	(811436, 5, 278407),
	(192178, 3, 278407),
	(755299, 9, 278407),
	(193364, 3, 278407),
	(331392, 8, 278407),
	(940658, 14, 278407),
	(791213, 11, 278407),
	(697298, 7, 278407),
	(569432, 7, 278407),
	(650727, 14, 278407),
	(362660, 10, 650727),
	(531563, 6, 650727),
	(529182, 18, 650727),
	(392562, 19, 650727),
	(594898, 17, 650727),
	(569432, 7, 650727),
	(901107, 15, 650727),
	(115892, 15, 650727),
	(185673, 1, 650727),
	(533694, 16, 650727),
	(811436, 5, 650727),
	(241384, 6, 650727),
	(812180, 10, 650727),
	(115892, 15, 650727),
	(454428, 19, 650727),
	(867162, 2, 650727),
	(628998, 12, 650727),
	(940658, 14, 650727),
	(714623, 4, 650727),
	(354194, 2, 650727),
	(594898, 18, 726072),
	(497699, 19, 726072),
	(590140, 10, 726072),
	(454428, 19, 726072),
	(698997, 5, 726072),
	(192178, 3, 726072),
	(726072, 14, 726072),
	(986404, 10, 726072),
	(750147, 10, 726072),
	(525628, 2, 726072),
	(115892, 15, 726072),
	(383756, 13, 726072),
	(383756, 13, 726072),
	(723141, 9, 726072),
	(241384, 6, 726072),
	(935284, 11, 726072),
	(870968, 7, 726072),
	(988503, 19, 726072),
	(608053, 17, 726072),
	(599411, 5, 726072),
	(722727, 4, 179398),
	(184778, 16, 179398),
	(270930, 12, 179398),
	(851659, 13, 179398),
	(949760, 10, 179398),
	(828178, 9, 179398),
	(722727, 4, 179398),
	(948905, 3, 179398),
	(533694, 16, 179398),
	(988503, 19, 179398),
	(726072, 14, 179398),
	(612718, 1, 179398),
	(430130, 16, 179398),
	(988503, 19, 179398),
	(149345, 15, 179398),
	(300610, 5, 179398),
	(935284, 11, 179398),
	(179398, 15, 179398),
	(806006, 16, 179398),
	(594898, 17, 179398),
	(454428, 19, 149345),
	(525628, 2, 149345),
	(750147, 10, 149345),
	(533991, 17, 149345),
	(594898, 18, 149345),
	(520554, 19, 149345),
	(525628, 2, 149345),
	(179398, 15, 149345),
	(750147, 10, 149345),
	(755299, 9, 149345),
	(718904, 11, 149345),
	(533694, 16, 149345),
	(722727, 4, 149345),
	(311271, 6, 149345),
	(313886, 7, 149345),
	(474658, 4, 149345),
	(966367, 17, 149345),
	(616821, 8, 149345),
	(599217, 8, 149345),
	(723141, 9, 149345),
	(983826, 11, 535407),
	(886036, 2, 535407),
	(192178, 3, 535407),
	(701253, 13, 535407),
	(106490, 17, 535407),
	(828965, 7, 535407),
	(733497, 3, 535407),
	(163280, 12, 535407),
	(181850, 17, 535407),
	(513560, 6, 535407),
	(278407, 13, 535407),
	(529182, 18, 535407),
	(726072, 14, 535407),
	(616123, 3, 535407),
	(886036, 2, 535407),
	(935284, 11, 535407),
	(185673, 1, 535407),
	(569432, 7, 535407),
	(714623, 4, 535407),
	(988503, 19, 535407),
	(841123, 15, 916827),
	(785615, 8, 916827),
	(901107, 15, 916827),
	(535407, 15, 916827),
	(311271, 6, 916827),
	(331392, 8, 916827),
	(722727, 4, 916827),
	(193364, 3, 916827),
	(514527, 6, 916827),
	(811436, 5, 916827),
	(901107, 15, 916827),
	(608053, 16, 916827),
	(650727, 14, 916827),
	(525628, 2, 916827),
	(738587, 7, 916827),
	(886036, 2, 916827),
	(755299, 9, 916827),
	(520554, 19, 916827),
	(983826, 11, 916827),
	(650727, 14, 916827),
	(599411, 5, 184778),
	(616821, 8, 184778),
	(608053, 16, 184778),
	(198626, 1, 184778),
	(935284, 11, 184778),
	(392562, 19, 184778),
	(270930, 13, 184778),
	(617885, 4, 184778),
	(986404, 10, 184778),
	(923974, 1, 184778),
	(697298, 7, 184778),
	(278407, 14, 184778),
	(812180, 10, 184778),
	(184778, 16, 184778),
	(533694, 16, 184778),
	(520554, 18, 184778),
	(525628, 2, 184778),
	(198626, 2, 184778),
	(185673, 1, 184778),
	(948905, 3, 184778),
	(616821, 8, 697399),
	(828178, 9, 697399),
	(569432, 8, 697399),
	(313886, 7, 697399),
	(106490, 17, 697399),
	(594898, 18, 697399),
	(755299, 9, 697399),
	(430130, 16, 697399),
	(594898, 17, 697399),
	(100754, 1, 697399),
	(828178, 9, 697399),
	(870968, 7, 697399),
	(785615, 8, 697399),
	(612718, 1, 697399),
	(529182, 18, 697399),
	(948905, 3, 697399),
	(300610, 5, 697399),
	(594898, 17, 697399),
	(870968, 6, 697399),
	(755299, 9, 697399),
	(569432, 7, 181850),
	(214274, 8, 181850),
	(569432, 8, 181850),
	(867162, 2, 181850),
	(870968, 6, 181850),
	(609074, 13, 181850),
	(214274, 8, 181850),
	(599217, 8, 181850),
	(616123, 2, 181850),
	(531563, 6, 181850),
	(569432, 7, 181850),
	(474658, 4, 181850),
	(924564, 1, 181850),
	(616821, 8, 181850),
	(966367, 17, 181850),
	(701253, 13, 181850),
	(531563, 6, 181850),
	(331392, 8, 181850),
	(403150, 12, 181850),
	(549861, 5, 181850),
	(594898, 18, 533991),
	(988503, 19, 533991),
	(149345, 15, 533991),
	(331392, 8, 533991),
	(594898, 17, 533991),
	(828965, 7, 533991),
	(474658, 4, 533991),
	(616821, 8, 533991),
	(616821, 8, 533991),
	(603739, 12, 533991),
	(718904, 11, 533991),
	(931434, 18, 533991),
	(599411, 5, 533991),
	(924564, 1, 533991),
	(828178, 9, 533991),
	(901107, 15, 533991),
	(948905, 3, 533991),
	(698997, 5, 533991),
	(569432, 8, 533991),
	(362660, 10, 533991),
	(599411, 5, 931434),
	(549861, 5, 931434),
	(525628, 2, 931434),
	(940658, 14, 931434),
	(311271, 6, 931434),
	(935284, 11, 931434),
	(828965, 7, 931434),
	(192178, 3, 931434),
	(983826, 11, 931434),
	(247153, 19, 931434),
	(791213, 11, 931434),
	(474658, 4, 931434),
	(686182, 18, 931434),
	(185673, 1, 931434),
	(811436, 5, 931434),
	(686182, 18, 931434),
	(733497, 3, 931434),
	(590140, 10, 931434),
	(192178, 3, 931434),
	(569432, 7, 931434),
	(525628, 2, 571913),
	(520554, 19, 571913),
	(533991, 17, 571913),
	(392562, 19, 571913),
	(697298, 7, 571913),
	(513560, 6, 571913),
	(569432, 7, 571913),
	(241384, 5, 571913),
	(723141, 9, 571913),
	(931434, 18, 571913),
	(738587, 7, 571913),
	(218411, 9, 571913),
	(714623, 4, 571913),
	(214274, 8, 571913),
	(198626, 2, 571913),
	(629473, 9, 571913),
	(785615, 8, 571913),
	(403150, 12, 571913),
	(870968, 7, 571913),
	(924564, 1, 571913),
	(403150, 12, 722070),
	(924564, 1, 722070),
	(430130, 16, 722070),
	(983826, 11, 722070),
	(520554, 18, 722070),
	(549861, 5, 722070),
	(247153, 19, 722070),
	(599217, 8, 722070),
	(740846, 4, 722070),
	(811436, 5, 722070),
	(916827, 16, 722070),
	(828178, 9, 722070),
	(331392, 8, 722070),
	(609074, 13, 722070),
	(452059, 14, 722070),
	(362660, 10, 722070),
	(192178, 3, 722070),
	(738587, 7, 722070),
	(497699, 19, 722070),
	(740846, 4, 722070),
	(278407, 14, 610090),
	(430130, 16, 610090),
	(740846, 3, 610090),
	(533991, 17, 610090),
	(828965, 7, 610090),
	(983826, 11, 610090),
	(755299, 9, 610090),
	(828965, 7, 610090),
	(697298, 7, 610090),
	(193364, 3, 610090),
	(949760, 10, 610090),
	(701253, 13, 610090),
	(430130, 16, 610090),
	(718904, 11, 610090),
	(811436, 5, 610090),
	(886036, 2, 610090),
	(184778, 16, 610090),
	(629473, 9, 610090),
	(733497, 3, 610090),
	(777155, 12, 610090);

INSERT INTO EstacionesTrabajo (id_estacion_trabajo, condicion_funcionamiento, ultimo_mantenimiento, tiempo_evaluacion, nombre) VALUES 
	(185673, 'EXCELENTE', '2025-11-26', 6.19, 'Ensamblaje'),
	(924564, 'EXCELENTE', '2026-08-24', 3.92, 'Soldadura'),
	(869462, 'EXCELENTE', '2025-08-04', 1.01, 'Pruebas'),
	(198626, 'EXCELENTE', '2025-04-24', 7.43, 'Empaque'),
	(354194, 'EXCELENTE', '2026-07-29', 2.84, 'Calidad'),
	(615984, 'EXCELENTE', '2026-05-26', 4.25, 'CNC'),
	(616123, 'EXCELENTE', '2025-02-20', 3.32, 'Fresado'),
	(799144, 'NORMAL', '2025-08-11', 5.83, 'Torno'),
	(193364, 'EXCELENTE', '2026-06-29', 7.21, 'Pintura'),
	(192178, 'EXCELENTE', '2026-10-13', 8.18, 'Inspección'),
	(261206, 'NORMAL', '2026-05-19', 4.95, 'Prototipado'),
	(474658, 'EXCELENTE', '2026-05-22', 3.68, 'Reparación'),
	(722727, 'EXCELENTE', '2025-11-14', 8.99, 'Mantenimiento'),
	(714623, 'NORMAL', '2025-09-13', 4.03, 'Calibración'),
	(367594, 'EXCELENTE', '2026-11-07', 5.57, 'Diseño'),
	(599411, 'EXCELENTE', '2026-07-03', 3.11, 'Programación'),
	(300610, 'EXCELENTE', '2025-10-21', 6.06, 'Estampado'),
	(971469, 'EXCELENTE', '2026-10-31', 2.08, 'Moldeado'),
	(514527, 'EXCELENTE', '2026-01-21', 5.02, 'Fundición'),
	(773792, 'NORMAL', '2025-02-14', 2.61, 'Pulido'),
	(531563, 'NORMAL', '2026-01-08', 1.53, 'Esmerilado'),
	(992201, 'NORMAL', '2026-10-20', 2.63, 'Corte'),
	(697298, 'EXCELENTE', '2025-04-23', 6.13, 'Taladrado'),
	(468069, 'EXCELENTE', '2025-09-07', 5.87, 'Acabado'),
	(569432, 'EXCELENTE', '2026-10-25', 1.07, 'Limpieza'),
	(785615, 'EXCELENTE', '2026-05-21', 1.57, 'Almacén'),
	(551951, 'NORMAL', '2026-10-17', 4.81, 'Embarque'),
	(331392, 'EXCELENTE', '2025-10-22', 7.24, 'Recepción'),
	(743103, 'EXCELENTE', '2025-05-30', 6.0, 'Clasificación'),
	(723141, 'EXCELENTE', '2026-01-17', 7.61, 'Doblar'),
	(307159, 'EXCELENTE', '2025-03-30', 6.56, 'SMT'),
	(629473, 'EXCELENTE', '2025-12-19', 2.63, 'DIP'),
	(583731, 'EXCELENTE', '2026-11-09', 5.96, 'Retrabajo'),
	(812180, 'EXCELENTE', '2025-08-11', 6.4, 'Burn-in'),
	(949760, 'NORMAL', '2026-09-16', 4.52, 'Etiquetado'),
	(766886, 'NORMAL', '2026-10-29', 4.74, 'Automatización'),
	(718904, 'EXCELENTE', '2025-05-02', 5.05, 'Robótica'),
	(184100, 'EXCELENTE', '2025-10-14', 7.37, 'Impresión'),
	(791213, 'NORMAL', '2026-06-02', 5.29, 'Troquelado'),
	(403150, 'EXCELENTE', '2026-11-03', 8.38, 'Termofijado'),
	(730776, 'NORMAL', '2025-06-29', 6.86, 'Inyección'),
	(603739, 'EXCELENTE', '2026-10-16', 1.48, 'Extrusión'),
	(628998, 'EXCELENTE', '2025-11-01', 1.15, 'Laminación'),
	(701253, 'EXCELENTE', '2026-06-16', 2.74, 'Serigrafía'),
	(710530, 'EXCELENTE', '2025-08-14', 8.07, 'Sublimación'),
	(796544, 'EXCELENTE', '2026-09-19', 3.16, 'Ensayo'),
	(278407, 'NORMAL', '2026-05-09', 4.98, 'Empalme'),
	(421342, 'EXCELENTE', '2026-02-05', 5.2, 'Precisión'),
	(940658, 'EXCELENTE', '2025-06-26', 3.16, 'Medición'),
	(726072, 'EXCELENTE', '2026-06-14', 8.01, 'Monitoreo');

INSERT INTO EtapasProduccion (id_estacion_trabajo, tiempo_completar_operacion, id_producto, numero_secuencia) VALUES 
	(278407.0, 826.1432, 185673.0, 1.0),
	(514527.0, 7859.3913, 185673.0, 2.0),
	(616123.0, 7865.0113, 185673.0, 3.0),
	(403150.0, 4894.2904, 185673.0, 4.0),
	(331392.0, 17.1867, 185673.0, 5.0),
	(531563.0, 949.5398, 185673.0, 6.0),
	(551951.0, 7497.9819, 185673.0, 7.0),
	(722727.0, 8685.1883, 185673.0, 8.0),
	(766886.0, 2302.9902, 185673.0, 9.0),
	(468069.0, 4925.4018, 185673.0, 10.0),
	(300610.0, 8856.2568, 924564.0, 1.0),
	(403150.0, 2905.7743, 924564.0, 2.0),
	(615984.0, 6670.2264, 924564.0, 3.0),
	(629473.0, 8841.5532, 924564.0, 4.0),
	(307159.0, 7768.3769, 924564.0, 5.0),
	(278407.0, 888.1197, 924564.0, 6.0),
	(468069.0, 6114.8672, 924564.0, 7.0),
	(603739.0, 4943.5086, 924564.0, 8.0),
	(812180.0, 3579.0935, 924564.0, 9.0),
	(599411.0, 8978.2801, 924564.0, 10.0),
	(583731.0, 9986.8377, 100754.0, 1.0),
	(726072.0, 9862.9234, 100754.0, 2.0),
	(718904.0, 3794.7504, 100754.0, 3.0),
	(307159.0, 2559.1695, 100754.0, 4.0),
	(701253.0, 6106.5132, 100754.0, 5.0),
	(569432.0, 2642.6461, 100754.0, 6.0),
	(743103.0, 9488.9027, 100754.0, 7.0),
	(791213.0, 6329.5268, 100754.0, 8.0),
	(799144.0, 8311.8427, 100754.0, 9.0),
	(261206.0, 5091.4365, 100754.0, 10.0),
	(603739.0, 5032.2185, 886036.0, 1.0),
	(971469.0, 6428.7133, 886036.0, 2.0),
	(799144.0, 4359.1576, 886036.0, 3.0),
	(198626.0, 665.9906, 886036.0, 4.0),
	(474658.0, 8509.3351, 886036.0, 5.0),
	(421342.0, 9303.8551, 886036.0, 6.0),
	(701253.0, 6410.1215, 886036.0, 7.0),
	(924564.0, 3516.3247, 886036.0, 8.0),
	(785615.0, 9439.4354, 886036.0, 9.0),
	(300610.0, 4481.9358, 886036.0, 10.0),
	(785615.0, 9768.2124, 340702.0, 1.0),
	(300610.0, 720.0569, 340702.0, 2.0),
	(514527.0, 4315.4051, 340702.0, 3.0),
	(474658.0, 609.7972, 340702.0, 4.0),
	(701253.0, 7803.7419, 340702.0, 5.0),
	(723141.0, 6136.37, 340702.0, 6.0),
	(628998.0, 8800.2462, 340702.0, 7.0),
	(184100.0, 8269.4095, 340702.0, 8.0),
	(261206.0, 1983.4529, 340702.0, 9.0),
	(726072.0, 1225.7743, 340702.0, 10.0),
	(307159.0, 2042.2608, 616123.0, 1.0),
	(185673.0, 4618.1485, 616123.0, 2.0),
	(331392.0, 7514.2889, 616123.0, 3.0),
	(514527.0, 6756.5975, 616123.0, 4.0),
	(628998.0, 9547.6817, 616123.0, 5.0),
	(551951.0, 8105.0371, 616123.0, 6.0),
	(701253.0, 2512.1676, 616123.0, 7.0),
	(971469.0, 4679.2055, 616123.0, 8.0),
	(796544.0, 5905.8409, 616123.0, 9.0),
	(766886.0, 8429.5549, 616123.0, 10.0),
	(714623.0, 7967.1353, 733497.0, 1.0),
	(403150.0, 6594.6769, 733497.0, 2.0),
	(603739.0, 612.8295, 733497.0, 3.0),
	(940658.0, 2897.8906, 733497.0, 4.0),
	(307159.0, 6460.7584, 733497.0, 5.0),
	(354194.0, 7321.4607, 733497.0, 6.0),
	(474658.0, 4808.7457, 733497.0, 7.0),
	(468069.0, 9882.2242, 733497.0, 8.0),
	(785615.0, 203.1589, 733497.0, 9.0),
	(184100.0, 9146.6782, 733497.0, 10.0),
	(992201.0, 2186.8196, 192178.0, 1.0),
	(603739.0, 5826.0725, 192178.0, 2.0),
	(198626.0, 4859.5758, 192178.0, 3.0),
	(940658.0, 2713.1397, 192178.0, 4.0),
	(185673.0, 1709.553, 192178.0, 5.0),
	(799144.0, 3363.8045, 192178.0, 6.0),
	(421342.0, 5256.3704, 192178.0, 7.0),
	(714623.0, 8018.321, 192178.0, 8.0),
	(569432.0, 8742.0984, 192178.0, 9.0),
	(785615.0, 8766.5636, 192178.0, 10.0),
	(278407.0, 6455.0685, 617885.0, 1.0),
	(307159.0, 8038.3599, 617885.0, 2.0),
	(629473.0, 2640.4323, 617885.0, 3.0),
	(193364.0, 8855.2445, 617885.0, 4.0),
	(796544.0, 5735.3675, 617885.0, 5.0),
	(615984.0, 4011.2092, 617885.0, 6.0),
	(514527.0, 402.3861, 617885.0, 7.0),
	(599411.0, 4008.2889, 617885.0, 8.0),
	(971469.0, 777.9666, 617885.0, 9.0),
	(367594.0, 3175.1979, 617885.0, 10.0),
	(785615.0, 4141.4818, 722727.0, 1.0),
	(949760.0, 4849.8427, 722727.0, 2.0),
	(730776.0, 8263.2354, 722727.0, 3.0),
	(261206.0, 789.7259, 722727.0, 4.0),
	(184100.0, 71.8319, 722727.0, 5.0),
	(569432.0, 9934.174, 722727.0, 6.0),
	(403150.0, 3516.7628, 722727.0, 7.0),
	(629473.0, 969.4982, 722727.0, 8.0),
	(791213.0, 4447.6693, 722727.0, 9.0),
	(940658.0, 9949.4568, 722727.0, 10.0),
	(403150.0, 4505.5644, 497296.0, 1.0),
	(718904.0, 8833.2625, 497296.0, 2.0),
	(192178.0, 5936.0006, 497296.0, 3.0),
	(697298.0, 2921.7683, 497296.0, 4.0),
	(971469.0, 4869.2552, 497296.0, 5.0),
	(791213.0, 8902.9808, 497296.0, 6.0),
	(307159.0, 645.8562, 497296.0, 7.0),
	(514527.0, 1289.3182, 497296.0, 8.0),
	(628998.0, 7948.345, 497296.0, 9.0),
	(799144.0, 3349.2001, 497296.0, 10.0),
	(796544.0, 8244.0108, 739969.0, 1.0),
	(331392.0, 448.3458, 739969.0, 2.0),
	(261206.0, 2681.9954, 739969.0, 3.0),
	(723141.0, 8119.1276, 739969.0, 4.0),
	(300610.0, 9111.1966, 739969.0, 5.0),
	(583731.0, 6528.1276, 739969.0, 6.0),
	(710530.0, 8487.3957, 739969.0, 7.0),
	(367594.0, 2193.6959, 739969.0, 8.0),
	(628998.0, 7394.3302, 739969.0, 9.0),
	(278407.0, 430.3002, 739969.0, 10.0),
	(583731.0, 8956.2073, 300610.0, 1.0),
	(723141.0, 6342.2089, 300610.0, 2.0),
	(261206.0, 7683.9676, 300610.0, 3.0),
	(403150.0, 4869.1216, 300610.0, 4.0),
	(628998.0, 8038.7137, 300610.0, 5.0),
	(629473.0, 2031.6976, 300610.0, 6.0),
	(331392.0, 6798.2432, 300610.0, 7.0),
	(599411.0, 9275.3756, 300610.0, 8.0),
	(726072.0, 9526.9167, 300610.0, 9.0),
	(971469.0, 3060.4883, 300610.0, 10.0),
	(551951.0, 9387.2002, 241384.0, 1.0),
	(185673.0, 8575.7998, 241384.0, 2.0),
	(723141.0, 9183.875, 241384.0, 3.0),
	(599411.0, 2864.4923, 241384.0, 4.0),
	(869462.0, 3842.1874, 241384.0, 5.0),
	(569432.0, 6909.2348, 241384.0, 6.0),
	(300610.0, 4990.947, 241384.0, 7.0),
	(615984.0, 3612.0704, 241384.0, 8.0),
	(791213.0, 2943.7761, 241384.0, 9.0),
	(403150.0, 2217.5965, 241384.0, 10.0),
	(628998.0, 5232.0321, 513560.0, 1.0),
	(924564.0, 214.5194, 513560.0, 2.0),
	(599411.0, 705.7333, 513560.0, 3.0),
	(718904.0, 3613.7641, 513560.0, 4.0),
	(743103.0, 6983.1614, 513560.0, 5.0),
	(531563.0, 463.47, 513560.0, 6.0),
	(723141.0, 8262.4791, 513560.0, 7.0),
	(474658.0, 6293.1822, 513560.0, 8.0),
	(710530.0, 3305.9498, 513560.0, 9.0),
	(812180.0, 6173.886, 513560.0, 10.0),
	(791213.0, 2696.074, 531563.0, 1.0),
	(185673.0, 7511.3084, 531563.0, 2.0),
	(743103.0, 8484.2965, 531563.0, 3.0),
	(628998.0, 8828.9786, 531563.0, 4.0),
	(514527.0, 1955.6519, 531563.0, 5.0),
	(714623.0, 360.5054, 531563.0, 6.0),
	(184100.0, 4286.1394, 531563.0, 7.0),
	(710530.0, 5321.0358, 531563.0, 8.0),
	(773792.0, 8268.963, 531563.0, 9.0),
	(421342.0, 7213.5353, 531563.0, 10.0),
	(714623.0, 743.97, 313886.0, 1.0),
	(403150.0, 293.2695, 313886.0, 2.0),
	(924564.0, 9371.3477, 313886.0, 3.0),
	(710530.0, 3032.3439, 313886.0, 4.0),
	(474658.0, 7395.3014, 313886.0, 5.0),
	(198626.0, 2242.9319, 313886.0, 6.0),
	(701253.0, 1875.3625, 313886.0, 7.0),
	(730776.0, 8831.6308, 313886.0, 8.0),
	(192178.0, 4509.7182, 313886.0, 9.0),
	(184100.0, 3518.3731, 313886.0, 10.0),
	(773792.0, 1304.7821, 828965.0, 1.0),
	(615984.0, 2784.0324, 828965.0, 2.0),
	(198626.0, 2865.0661, 828965.0, 3.0),
	(743103.0, 5619.4483, 828965.0, 4.0),
	(514527.0, 5398.3516, 828965.0, 5.0),
	(468069.0, 2235.8282, 828965.0, 6.0),
	(403150.0, 2347.0843, 828965.0, 7.0),
	(616123.0, 2340.018, 828965.0, 8.0),
	(599411.0, 176.9315, 828965.0, 9.0),
	(766886.0, 6981.8649, 828965.0, 10.0),
	(421342.0, 3457.8116, 569432.0, 1.0),
	(697298.0, 197.0146, 569432.0, 2.0),
	(949760.0, 4336.045, 569432.0, 3.0),
	(193364.0, 1223.4717, 569432.0, 4.0),
	(628998.0, 6571.9763, 569432.0, 5.0),
	(616123.0, 2693.293, 569432.0, 6.0),
	(331392.0, 8041.4398, 569432.0, 7.0),
	(300610.0, 8962.9353, 569432.0, 8.0),
	(710530.0, 8051.6124, 569432.0, 9.0),
	(992201.0, 8495.4342, 569432.0, 10.0),
	(421342.0, 8194.9326, 174536.0, 1.0),
	(949760.0, 1156.7877, 174536.0, 2.0),
	(718904.0, 2759.6209, 174536.0, 3.0),
	(603739.0, 6151.6626, 174536.0, 4.0),
	(531563.0, 3186.5328, 174536.0, 5.0),
	(193364.0, 6250.4321, 174536.0, 6.0),
	(791213.0, 1265.2901, 174536.0, 7.0),
	(940658.0, 9448.0368, 174536.0, 8.0),
	(198626.0, 9930.3347, 174536.0, 9.0),
	(474658.0, 7340.0003, 174536.0, 10.0),
	(710530.0, 214.1404, 162962.0, 1.0),
	(354194.0, 8850.9351, 162962.0, 2.0),
	(701253.0, 9432.9828, 162962.0, 3.0),
	(193364.0, 8728.9894, 162962.0, 4.0),
	(531563.0, 7004.3663, 162962.0, 5.0),
	(629473.0, 7332.2626, 162962.0, 6.0),
	(812180.0, 7703.8539, 162962.0, 7.0),
	(474658.0, 9655.7594, 162962.0, 8.0),
	(628998.0, 8900.3798, 162962.0, 9.0),
	(367594.0, 8001.7003, 162962.0, 10.0),
	(949760.0, 4837.9592, 743103.0, 1.0),
	(615984.0, 6598.4146, 743103.0, 2.0),
	(192178.0, 1299.9105, 743103.0, 3.0),
	(421342.0, 7936.3631, 743103.0, 4.0),
	(924564.0, 5992.2872, 743103.0, 5.0),
	(766886.0, 1370.4179, 743103.0, 6.0),
	(531563.0, 5056.4538, 743103.0, 7.0),
	(773792.0, 1199.9554, 743103.0, 8.0),
	(198626.0, 9703.8821, 743103.0, 9.0),
	(722727.0, 2273.6529, 743103.0, 10.0),
	(185673.0, 5728.317, 967015.0, 1.0),
	(468069.0, 5515.2684, 967015.0, 2.0),
	(726072.0, 5084.3599, 967015.0, 3.0),
	(924564.0, 5526.3218, 967015.0, 4.0),
	(791213.0, 3236.2782, 967015.0, 5.0),
	(474658.0, 8995.9577, 967015.0, 6.0),
	(615984.0, 4698.0165, 967015.0, 7.0),
	(697298.0, 1955.6867, 967015.0, 8.0),
	(869462.0, 823.3472, 967015.0, 9.0),
	(551951.0, 444.503, 967015.0, 10.0),
	(193364.0, 609.4098, 227623.0, 1.0),
	(722727.0, 9949.6998, 227623.0, 2.0),
	(766886.0, 6962.7858, 227623.0, 3.0),
	(331392.0, 3947.9894, 227623.0, 4.0),
	(940658.0, 5093.0142, 227623.0, 5.0),
	(403150.0, 9811.0375, 227623.0, 6.0),
	(367594.0, 188.2565, 227623.0, 7.0),
	(799144.0, 577.4068, 227623.0, 8.0),
	(949760.0, 4753.6643, 227623.0, 9.0),
	(714623.0, 2881.8974, 227623.0, 10.0),
	(468069.0, 8326.2863, 583731.0, 1.0),
	(726072.0, 5296.7238, 583731.0, 2.0),
	(949760.0, 2260.2967, 583731.0, 3.0),
	(714623.0, 6213.7768, 583731.0, 4.0),
	(701253.0, 418.4967, 583731.0, 5.0),
	(354194.0, 567.695, 583731.0, 6.0),
	(766886.0, 3245.1398, 583731.0, 7.0),
	(629473.0, 6170.1598, 583731.0, 8.0),
	(184100.0, 3200.5333, 583731.0, 9.0),
	(791213.0, 8936.0835, 583731.0, 10.0),
	(701253.0, 8917.0547, 808211.0, 1.0),
	(710530.0, 5644.5324, 808211.0, 2.0),
	(551951.0, 326.7635, 808211.0, 3.0),
	(569432.0, 8576.0841, 808211.0, 4.0),
	(354194.0, 284.3247, 808211.0, 5.0),
	(791213.0, 1322.1797, 808211.0, 6.0),
	(468069.0, 9373.2971, 808211.0, 7.0),
	(940658.0, 8801.8035, 808211.0, 8.0),
	(603739.0, 8449.9793, 808211.0, 9.0),
	(185673.0, 8119.1901, 808211.0, 10.0),
	(583731.0, 8654.4126, 561036.0, 1.0),
	(603739.0, 8757.369, 561036.0, 2.0),
	(924564.0, 7391.279, 561036.0, 3.0),
	(785615.0, 7955.6352, 561036.0, 4.0),
	(184100.0, 3594.3073, 561036.0, 5.0),
	(403150.0, 2959.3629, 561036.0, 6.0),
	(796544.0, 3995.0132, 561036.0, 7.0),
	(949760.0, 3757.7203, 561036.0, 8.0),
	(278407.0, 6327.074, 561036.0, 9.0),
	(307159.0, 9892.5574, 561036.0, 10.0),
	(468069.0, 4099.8101, 922695.0, 1.0),
	(193364.0, 4397.5862, 922695.0, 2.0),
	(531563.0, 2029.4336, 922695.0, 3.0),
	(421342.0, 6461.2638, 922695.0, 4.0),
	(799144.0, 6245.6478, 922695.0, 5.0),
	(615984.0, 7631.5957, 922695.0, 6.0),
	(949760.0, 379.9153, 922695.0, 7.0),
	(971469.0, 9542.5404, 922695.0, 8.0),
	(616123.0, 8148.0311, 922695.0, 9.0),
	(940658.0, 8251.3928, 922695.0, 10.0),
	(924564.0, 8606.203, 184100.0, 1.0),
	(192178.0, 9031.4587, 184100.0, 2.0),
	(307159.0, 6048.9924, 184100.0, 3.0),
	(531563.0, 3863.511, 184100.0, 4.0),
	(714623.0, 2270.0967, 184100.0, 5.0),
	(940658.0, 9229.9104, 184100.0, 6.0),
	(785615.0, 566.9942, 184100.0, 7.0),
	(603739.0, 3384.3677, 184100.0, 8.0),
	(354194.0, 3215.2918, 184100.0, 9.0),
	(766886.0, 6921.3067, 184100.0, 10.0),
	(722727.0, 9938.1776, 662099.0, 1.0),
	(261206.0, 7507.0868, 662099.0, 2.0),
	(184100.0, 2153.5746, 662099.0, 3.0),
	(869462.0, 2461.3278, 662099.0, 4.0),
	(766886.0, 6388.6723, 662099.0, 5.0),
	(785615.0, 7872.2351, 662099.0, 6.0),
	(599411.0, 2266.5067, 662099.0, 7.0),
	(531563.0, 7039.9608, 662099.0, 8.0),
	(583731.0, 5366.3372, 662099.0, 9.0),
	(278407.0, 9833.8842, 662099.0, 10.0),
	(184100.0, 8620.6454, 777155.0, 1.0),
	(971469.0, 8556.814, 777155.0, 2.0),
	(403150.0, 59.7993, 777155.0, 3.0),
	(474658.0, 8818.0187, 777155.0, 4.0),
	(723141.0, 1583.9768, 777155.0, 5.0),
	(278407.0, 9013.1254, 777155.0, 6.0),
	(421342.0, 7662.7401, 777155.0, 7.0),
	(710530.0, 9693.7121, 777155.0, 8.0),
	(796544.0, 4569.6913, 777155.0, 9.0),
	(812180.0, 4819.1376, 777155.0, 10.0),
	(468069.0, 9452.0768, 603739.0, 1.0),
	(629473.0, 2502.68, 603739.0, 2.0),
	(300610.0, 8745.4484, 603739.0, 3.0),
	(403150.0, 975.8467, 603739.0, 4.0),
	(785615.0, 966.8861, 603739.0, 5.0),
	(718904.0, 2920.2196, 603739.0, 6.0),
	(949760.0, 5419.7167, 603739.0, 7.0),
	(710530.0, 7978.9642, 603739.0, 8.0),
	(796544.0, 1473.42, 603739.0, 9.0),
	(193364.0, 9858.175, 603739.0, 10.0),
	(971469.0, 6995.2918, 120276.0, 1.0),
	(474658.0, 8040.3496, 120276.0, 2.0),
	(615984.0, 6695.0709, 120276.0, 3.0),
	(192178.0, 7127.9589, 120276.0, 4.0),
	(697298.0, 8683.8737, 120276.0, 5.0),
	(766886.0, 9184.8323, 120276.0, 6.0),
	(603739.0, 475.3872, 120276.0, 7.0),
	(616123.0, 9059.2945, 120276.0, 8.0),
	(710530.0, 9343.6241, 120276.0, 9.0),
	(599411.0, 8224.4561, 120276.0, 10.0),
	(796544.0, 9336.509, 328507.0, 1.0),
	(583731.0, 4293.1975, 328507.0, 2.0),
	(603739.0, 7142.0814, 328507.0, 3.0),
	(701253.0, 9635.938, 328507.0, 4.0),
	(599411.0, 7386.81, 328507.0, 5.0),
	(184100.0, 2531.7103, 328507.0, 6.0),
	(367594.0, 6144.7375, 328507.0, 7.0),
	(261206.0, 2291.3915, 328507.0, 8.0),
	(629473.0, 9855.822, 328507.0, 9.0),
	(710530.0, 1921.2228, 328507.0, 10.0),
	(198626.0, 2167.2854, 609074.0, 1.0),
	(697298.0, 4108.3085, 609074.0, 2.0),
	(949760.0, 201.8285, 609074.0, 3.0),
	(722727.0, 1101.4884, 609074.0, 4.0),
	(924564.0, 6737.0722, 609074.0, 5.0),
	(261206.0, 6323.0732, 609074.0, 6.0),
	(773792.0, 8206.7769, 609074.0, 7.0),
	(514527.0, 2764.9339, 609074.0, 8.0),
	(184100.0, 2674.28, 609074.0, 9.0),
	(421342.0, 5849.2712, 609074.0, 10.0),
	(940658.0, 2389.4152, 278407.0, 1.0),
	(791213.0, 9836.1424, 278407.0, 2.0),
	(796544.0, 9777.6017, 278407.0, 3.0),
	(726072.0, 9100.694, 278407.0, 4.0),
	(722727.0, 5878.0613, 278407.0, 5.0),
	(615984.0, 1890.3058, 278407.0, 6.0),
	(628998.0, 3868.7768, 278407.0, 7.0),
	(300610.0, 716.7327, 278407.0, 8.0),
	(603739.0, 1994.2985, 278407.0, 9.0),
	(743103.0, 6575.6293, 278407.0, 10.0),
	(949760.0, 6005.1675, 650727.0, 1.0),
	(421342.0, 9787.6621, 650727.0, 2.0),
	(723141.0, 3220.8109, 650727.0, 3.0),
	(185673.0, 3269.8561, 650727.0, 4.0),
	(531563.0, 6103.3058, 650727.0, 5.0),
	(474658.0, 2880.0777, 650727.0, 6.0),
	(869462.0, 6344.7323, 650727.0, 7.0),
	(514527.0, 7108.4473, 650727.0, 8.0),
	(773792.0, 6907.9769, 650727.0, 9.0),
	(603739.0, 4648.6001, 650727.0, 10.0),
	(403150.0, 7048.1438, 726072.0, 1.0),
	(599411.0, 3110.8894, 726072.0, 2.0),
	(796544.0, 6512.7449, 726072.0, 3.0),
	(710530.0, 8284.6139, 726072.0, 4.0),
	(474658.0, 5518.3598, 726072.0, 5.0),
	(367594.0, 379.1144, 726072.0, 6.0),
	(192178.0, 8088.4883, 726072.0, 7.0),
	(766886.0, 6921.3776, 726072.0, 8.0),
	(307159.0, 7688.5547, 726072.0, 9.0),
	(743103.0, 9673.3395, 726072.0, 10.0),
	(743103.0, 2222.79, 179398.0, 1.0),
	(766886.0, 8184.5412, 179398.0, 2.0),
	(421342.0, 9107.9039, 179398.0, 3.0),
	(718904.0, 8380.7223, 179398.0, 4.0),
	(796544.0, 3725.8428, 179398.0, 5.0),
	(531563.0, 4383.5106, 179398.0, 6.0),
	(583731.0, 6903.0944, 179398.0, 7.0),
	(924564.0, 5512.6946, 179398.0, 8.0),
	(992201.0, 8754.2924, 179398.0, 9.0),
	(474658.0, 2800.3296, 179398.0, 10.0),
	(184100.0, 9214.9864, 149345.0, 1.0),
	(629473.0, 1915.178, 149345.0, 2.0),
	(722727.0, 1620.9782, 149345.0, 3.0),
	(971469.0, 6969.9205, 149345.0, 4.0),
	(421342.0, 8708.1715, 149345.0, 5.0),
	(940658.0, 1503.9432, 149345.0, 6.0),
	(569432.0, 2412.3377, 149345.0, 7.0),
	(766886.0, 5456.878, 149345.0, 8.0),
	(185673.0, 2242.6129, 149345.0, 9.0),
	(193364.0, 6151.0677, 149345.0, 10.0),
	(615984.0, 4568.2925, 535407.0, 1.0),
	(924564.0, 65.5448, 535407.0, 2.0),
	(514527.0, 5881.2201, 535407.0, 3.0),
	(331392.0, 1218.8267, 535407.0, 4.0),
	(791213.0, 1264.1301, 535407.0, 5.0),
	(971469.0, 9205.4858, 535407.0, 6.0),
	(730776.0, 4162.8201, 535407.0, 7.0),
	(629473.0, 1404.2707, 535407.0, 8.0),
	(799144.0, 3894.9906, 535407.0, 9.0),
	(718904.0, 3661.2525, 535407.0, 10.0),
	(992201.0, 1125.4476, 916827.0, 1.0),
	(723141.0, 4701.6913, 916827.0, 2.0),
	(971469.0, 4735.7803, 916827.0, 3.0),
	(726072.0, 5468.0239, 916827.0, 4.0),
	(192178.0, 8112.6341, 916827.0, 5.0),
	(722727.0, 5690.5453, 916827.0, 6.0),
	(743103.0, 8181.2959, 916827.0, 7.0),
	(551951.0, 4983.0356, 916827.0, 8.0),
	(629473.0, 9364.8834, 916827.0, 9.0),
	(514527.0, 4115.5125, 916827.0, 10.0),
	(791213.0, 7083.3063, 184778.0, 1.0),
	(615984.0, 8970.5432, 184778.0, 2.0),
	(583731.0, 5479.338, 184778.0, 3.0),
	(193364.0, 1944.6308, 184778.0, 4.0),
	(971469.0, 6946.4446, 184778.0, 5.0),
	(812180.0, 1376.2962, 184778.0, 6.0),
	(940658.0, 9935.3473, 184778.0, 7.0),
	(629473.0, 6866.8346, 184778.0, 8.0),
	(261206.0, 3070.4045, 184778.0, 9.0),
	(300610.0, 5174.5026, 184778.0, 10.0),
	(354194.0, 9976.036, 697399.0, 1.0),
	(474658.0, 5323.1471, 697399.0, 2.0),
	(710530.0, 8920.718, 697399.0, 3.0),
	(583731.0, 3341.8858, 697399.0, 4.0),
	(193364.0, 4608.8965, 697399.0, 5.0),
	(300610.0, 8365.7636, 697399.0, 6.0),
	(701253.0, 6804.988, 697399.0, 7.0),
	(730776.0, 6067.6055, 697399.0, 8.0),
	(743103.0, 228.2441, 697399.0, 9.0),
	(192178.0, 130.5748, 697399.0, 10.0),
	(940658.0, 1586.5042, 181850.0, 1.0),
	(184100.0, 7202.9657, 181850.0, 2.0),
	(799144.0, 265.0683, 181850.0, 3.0),
	(468069.0, 4543.5396, 181850.0, 4.0),
	(603739.0, 3789.4402, 181850.0, 5.0),
	(766886.0, 692.0987, 181850.0, 6.0),
	(403150.0, 1326.4024, 181850.0, 7.0),
	(185673.0, 8410.2496, 181850.0, 8.0),
	(474658.0, 3400.6264, 181850.0, 9.0),
	(628998.0, 1008.7861, 181850.0, 10.0),
	(184100.0, 3526.4559, 533991.0, 1.0),
	(971469.0, 5459.891, 533991.0, 2.0),
	(723141.0, 5194.1768, 533991.0, 3.0),
	(949760.0, 9915.1726, 533991.0, 4.0),
	(421342.0, 2179.4482, 533991.0, 5.0),
	(551951.0, 5935.7077, 533991.0, 6.0),
	(193364.0, 1984.6106, 533991.0, 7.0),
	(331392.0, 1137.6921, 533991.0, 8.0),
	(367594.0, 3753.4396, 533991.0, 9.0),
	(940658.0, 8685.258, 533991.0, 10.0),
	(766886.0, 3949.0602, 931434.0, 1.0),
	(791213.0, 2863.7557, 931434.0, 2.0),
	(184100.0, 5003.9506, 931434.0, 3.0),
	(599411.0, 4149.8495, 931434.0, 4.0),
	(569432.0, 6659.2776, 931434.0, 5.0),
	(722727.0, 5471.3452, 931434.0, 6.0),
	(971469.0, 2310.8338, 931434.0, 7.0),
	(421342.0, 3521.9166, 931434.0, 8.0),
	(185673.0, 6897.461, 931434.0, 9.0),
	(367594.0, 860.7427, 931434.0, 10.0),
	(722727.0, 8784.5969, 571913.0, 1.0),
	(474658.0, 2894.8832, 571913.0, 2.0),
	(599411.0, 2263.9845, 571913.0, 3.0),
	(743103.0, 893.6721, 571913.0, 4.0),
	(628998.0, 8220.08, 571913.0, 5.0),
	(367594.0, 2871.1375, 571913.0, 6.0),
	(940658.0, 6250.5056, 571913.0, 7.0),
	(697298.0, 8041.0091, 571913.0, 8.0),
	(569432.0, 509.0538, 571913.0, 9.0),
	(307159.0, 4949.5784, 571913.0, 10.0),
	(701253.0, 3460.0797, 722070.0, 1.0),
	(193364.0, 1757.9275, 722070.0, 2.0),
	(583731.0, 6339.352, 722070.0, 3.0),
	(616123.0, 7539.1285, 722070.0, 4.0),
	(940658.0, 9498.2171, 722070.0, 5.0),
	(603739.0, 8402.1782, 722070.0, 6.0),
	(718904.0, 2431.9061, 722070.0, 7.0),
	(615984.0, 245.5511, 722070.0, 8.0),
	(307159.0, 7471.4336, 722070.0, 9.0),
	(421342.0, 561.3131, 722070.0, 10.0),
	(261206.0, 1314.4912, 610090.0, 1.0),
	(367594.0, 8721.994, 610090.0, 2.0),
	(924564.0, 4610.3901, 610090.0, 3.0),
	(468069.0, 2386.8993, 610090.0, 4.0),
	(992201.0, 771.3618, 610090.0, 5.0),
	(354194.0, 1233.4731, 610090.0, 6.0),
	(710530.0, 9876.1018, 610090.0, 7.0),
	(192178.0, 5348.1847, 610090.0, 8.0),
	(615984.0, 8605.9158, 610090.0, 9.0),
	(569432.0, 7597.7392, 610090.0, 10.0);


--------------------
-- ETAPA 03: Indices de la Base de Datos.
--  Los indices considerados son para optimizar consultas, vistas y procedimientos.
--  No se crean indices en tablas transitivas con una alta actividad de escritura.
--------------------

-- -- Tabla de `MateriasPrimas`
CREATE OR REPLACE INDEX idx_materias_cantidad ON MateriasPrimas (cantidad);

-- -- Tabla de `Productos`
CREATE OR REPLACE INDEX idx_productos_cantidad ON Productos (cantidad);

-- -- Tabla de `EstacionesTrabajo`
CREATE OR REPLACE INDEX idx_estaciones_condicion_condicion_funcionamiento ON EstacionesTrabajo (condicion_funcionamiento);
CREATE OR REPLACE INDEX idx_estaciones_condicion_ultimo_mantenimiento ON EstacionesTrabajo (ultimo_mantenimiento);

-- -- Tabla de `Ordenes`
CREATE OR REPLACE INDEX idx_ordenes_fecha_peticion ON Ordenes (fecha_peticion);
CREATE OR REPLACE INDEX idx_ordenes_estado ON Ordenes (estado);


--------------------
-- ETAPA 04: Usuarios y roles de la Base de Datos.
--  Usuarios específicos para el acceso y consulta de la BD según su gerencia o área de trabajo
--  Roles para los DEFINERs en vistas, procedimientos y funciones
--------------------

-- Role y usuarios asociados al área de ventas
CREATE OR REPLACE ROLE role_ventas;
    CREATE USER 'gerente_ventas'@'localhost' IDENTIFIED BY 'ventas';
    GRANT 'role_ventas' TO 'gerente_ventas'@'localhost';
    GRANT SELECT ON Ordenes TO 'gerente_ventas'@'localhost';
    GRANT SELECT ON OrdenesProductos TO 'gerente_ventas'@'localhost';
    SET DEFAULT ROLE 'role_ventas' FOR 'gerente_ventas'@'localhost';

    CREATE USER 'empleado_ventas'@'localhost' IDENTIFIED BY 'ventas';
    GRANT 'role_ventas' TO 'empleado_ventas'@'localhost';
    SET DEFAULT ROLE 'role_ventas' FOR 'empleado_ventas'@'localhost';

-- Role y usuarios asociados al área de almacén
CREATE OR REPLACE ROLE role_almacen;
    CREATE USER 'gerente_almacen'@'localhost' IDENTIFIED BY 'almacen';
    GRANT 'role_almacen' TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON MateriasPrimas TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON Productos TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON Proveedores TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON Requerimientos TO 'gerente_almacen'@'localhost';
    SET DEFAULT ROLE 'role_almacen' FOR 'gerente_almacen'@'localhost';

    CREATE USER 'empleado_almacen'@'localhost' IDENTIFIED BY 'almacen';
    GRANT 'role_almacen' TO 'empleado_almacen'@'localhost';
    SET DEFAULT ROLE 'role_almacen' FOR 'empleado_almacen'@'localhost';

-- Role y usuarios asociados al área de producción 
CREATE OR REPLACE ROLE role_produccion;
    CREATE USER 'gerente_produccion'@'localhost' IDENTIFIED BY 'produccion';
    GRANT 'role_produccion' TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON Productos TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON OrdenesProductos TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON EtapasProduccion TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON EstacionesTrabajo TO 'gerente_produccion'@'localhost';
    SET DEFAULT ROLE 'role_produccion' FOR 'gerente_produccion'@'localhost';

    CREATE USER 'empleado_produccion'@'localhost' IDENTIFIED BY 'produccion';
    GRANT 'role_produccion' TO 'empleado_produccion'@'localhost';
    SET DEFAULT ROLE 'role_produccion' FOR 'empleado_produccion'@'localhost';

-- Role y usuarios asociados al área de mantenimiento 
CREATE OR REPLACE ROLE role_mantenimiento;
    CREATE USER 'gerente_mantenimiento'@'localhost' IDENTIFIED BY 'mantenimiento';
    GRANT 'role_mantenimiento' TO 'gerente_mantenimiento'@'localhost';
    GRANT SELECT ON EstacionesTrabajo TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON EtapasProduccion TO 'gerente_produccion'@'localhost';
    SET DEFAULT ROLE 'role_mantenimiento' FOR 'gerente_mantenimiento'@'localhost';

    CREATE USER 'empleado_mantenimiento'@'localhost' IDENTIFIED BY 'mantenimiento';
    GRANT 'role_mantenimiento' TO 'empleado_mantenimiento'@'localhost';
    SET DEFAULT ROLE 'role_mantenimiento' FOR 'empleado_mantenimiento'@'localhost';


-- Roles asociados a procedimientos y funciones almacenados
CREATE OR REPLACE ROLE role_sp__crear_ordenes;
    GRANT INSERT ON Ordenes TO role_sp__crear_ordenes;
    GRANT INSERT ON OrdenesProductos TO role_sp__crear_ordenes;
    GRANT SELECT(id_producto, precio_unidad) ON Productos TO role_sp__crear_ordenes;
    GRANT CREATE TEMPORARY TABLES ON LineaEnsamblaje.* TO role_sp__crear_ordenes;

CREATE OR REPLACE ROLE role_sp__buscar_orden;
    GRANT SELECT(id_orden, total) ON Ordenes TO role_sp__buscar_orden;
    GRANT SELECT(id_orden, id_producto, cantidad_unidades, subtotal) ON OrdenesProductos TO role_sp__buscar_orden;
    GRANT SELECT(id_producto, nombre) ON Productos TO role_sp__buscar_orden;

CREATE OR REPLACE ROLE role_st__eliminar_orden;
    GRANT SELECT(id_orden) ON Ordenes TO role_st__eliminar_orden;
    GRANT SELECT(id_orden) ON OrdenesProductos TO role_st__eliminar_orden;
    GRANT DELETE ON Ordenes TO role_st__eliminar_orden;
    GRANT DELETE ON OrdenesProductos TO role_st__eliminar_orden;

CREATE OR REPLACE ROLE role_st__actualizar_orden;
    GRANT SELECT(id_orden, estado) ON Ordenes TO role_st__actualizar_orden;
    GRANT SELECT(id_orden, estado) ON OrdenesProductos TO role_st__actualizar_orden;
    GRANT UPDATE(estado) ON Ordenes TO role_st__actualizar_orden;

CREATE OR REPLACE ROLE role_sp__actualizar_productos_orden;
    GRANT SELECT(id_orden, id_producto, estado, cantidad_unidades) ON OrdenesProductos TO role_sp__actualizar_productos_orden;
    GRANT SELECT(id_producto, cantidad) ON Productos TO role_sp__actualizar_productos_orden;
    GRANT UPDATE(estado) ON OrdenesProductos TO role_sp__actualizar_productos_orden;
    GRANT UPDATE(cantidad) ON Productos TO role_sp__actualizar_productos_orden;

CREATE OR REPLACE ROLE role_sp__producir_producto;
    GRANT SELECT(id_materia_prima, id_producto, cantidad) ON Requerimientos TO role_sp__producir_producto;
    GRANT SELECT(id_materia_prima, nombre, cantidad) ON MateriasPrimas TO role_sp__producir_producto;
    GRANT SELECT(id_producto, cantidad) ON Productos TO role_sp__producir_producto;
    GRANT UPDATE(cantidad) ON MateriasPrimas TO role_sp__producir_producto;
    GRANT UPDATE(cantidad) ON Productos TO role_sp__producir_producto;
    GRANT CREATE TEMPORARY TABLES ON LineaEnsamblaje.* TO role_sp__producir_producto;

CREATE OR REPLACE ROLE role_sp__ordenar_materias_primas;
    GRANT SELECT(id_materia_prima, cantidad) ON MateriasPrimas TO role_sp__ordenar_materias_primas;
    GRANT UPDATE(cantidad) ON MateriasPrimas TO role_sp__ordenar_materias_primas;

CREATE OR REPLACE ROLE role_sp__actualizar_condicion_estacion_trabajo;
    GRANT SELECT(id_estacion_trabajo, condicion_funcionamiento) ON EstacionesTrabajo TO role_sp__actualizar_condicion_estacion_trabajo;
    GRANT UPDATE(condicion_funcionamiento, ultimo_mantenimiento) ON EstacionesTrabajo TO role_sp__actualizar_condicion_estacion_trabajo;

-- Roles asociados a vistas
CREATE OR REPLACE ROLE role_view__resumen_ordenes;
    GRANT SELECT(fecha_peticion, total, estado) ON Ordenes TO role_view__resumen_ordenes;

CREATE OR REPLACE ROLE role_view__materias_disponibles;
    GRANT SELECT(nombre, cantidad) ON MateriasPrimas TO role_view__materias_disponibles;

CREATE OR REPLACE ROLE role_view__cantidad_producto;
    GRANT SELECT(id_producto, nombre, precio_unidad, cantidad) ON Productos TO role_view__cantidad_producto;

CREATE OR REPLACE ROLE role_view__ordenes_pendientes;
    GRANT SELECT(id_orden, comprador, fecha_peticion, estado) ON Ordenes TO role_view__ordenes_pendientes;

CREATE OR REPLACE ROLE role_view__condicion_estacion_trabajo;
    GRANT SELECT(id_estacion_trabajo, nombre, condicion_funcionamiento) ON EstacionesTrabajo TO role_view__condicion_estacion_trabajo;

CREATE OR REPLACE ROLE role_view__productos_ensamblar_pendientes;
    GRANT SELECT(id_producto, cantidad_unidades, estado) ON OrdenesProductos TO role_view__productos_ensamblar_pendientes;
    GRANT SELECT(id_producto, nombre, cantidad) ON Productos TO role_view__productos_ensamblar_pendientes;

CREATE OR REPLACE ROLE role_view__demanda_productos;
    GRANT SELECT(id_producto, cantidad_unidades) ON OrdenesProductos TO role_view__demanda_productos;
    GRANT SELECT(id_producto, nombre) ON Productos TO role_view__demanda_productos;

CREATE OR REPLACE ROLE role_view__tiempo_ensamblaje;
    GRANT SELECT(id_producto, tiempo_completar_operacion) ON EtapasProduccion TO role_view__tiempo_ensamblaje;
    GRANT SELECT(id_producto, nombre) ON Productos TO role_view__tiempo_ensamblaje;

CREATE OR REPLACE ROLE role_view__productos_sin_ensamblaje_posible;
    GRANT SELECT(id_producto) ON Productos TO role_view__productos_sin_ensamblaje_posible;
    GRANT SELECT(id_producto, id_estacion_trabajo) ON EtapasProduccion TO role_view__productos_sin_ensamblaje_posible;
    GRANT SELECT(id_estacion_trabajo, condicion_funcionamiento) ON EstacionesTrabajo TO role_view__productos_sin_ensamblaje_posible;

CREATE OR REPLACE ROLE role_view__carga_trabajo_estacion;
    GRANT SELECT(id_estacion_trabajo, id_producto, tiempo_completar_operacion) ON EtapasProduccion TO role_view__carga_trabajo_estacion;
    GRANT SELECT(id_estacion_trabajo, nombre) ON EstacionesTrabajo TO role_view__carga_trabajo_estacion;


--------------------
-- ETAPA 05: Definición de vistas representativas de la Base de Datos.
--  Vistas empleadas para presentar los datos en una UI 
--  Configuración de los privilegios para que los roles representativos puedan SELECT sus respectivas vistas
--------------------

-- Resumes de ordenes del último mes
CREATE OR REPLACE 
    DEFINER = role_view__resumen_ordenes
VIEW view__resumen_ordenes AS
    SELECT 
        fecha_peticion, 
        estado,
        COUNT(total) AS `num_ventas`,
        SUM(total) AS `total`,
        AVG(total) AS `promedio`
    FROM Ordenes
    WHERE TIMESTAMPDIFF(MONTH, fecha_peticion, CURDATE()) < 1
    GROUP BY fecha_peticion, estado
    ORDER BY fecha_peticion;
GRANT SELECT ON view__resumen_ordenes TO role_ventas;

-- Materias primas disponibles
CREATE OR REPLACE 
    DEFINER = role_view__materias_disponibles
VIEW view__materias_disponibles AS
    SELECT
        nombre,
        cantidad
    FROM MateriasPrimas
    ORDER BY cantidad;
GRANT SELECT ON view__materias_disponibles TO role_almacen;
GRANT SELECT ON view__materias_disponibles TO role_produccion;

-- Lista de productos 
CREATE OR REPLACE 
    DEFINER = role_view__cantidad_producto
VIEW view__cantidad_producto AS
    SELECT 
        id_producto,
        nombre,
        precio_unidad,
        cantidad
    FROM Productos
    ORDER BY precio_unidad;
GRANT SELECT ON view__cantidad_producto TO role_ventas;
GRANT SELECT ON view__cantidad_producto TO role_almacen;
GRANT SELECT ON view__cantidad_producto TO role_produccion;

-- Lista de todas las ordenes
CREATE OR REPLACE 
    DEFINER = role_view__ordenes_pendientes
VIEW view__ordenes AS
    SELECT 
        id_orden,
        comprador,
        fecha_peticion,
        estado
    FROM Ordenes
    ORDER BY fecha_peticion;
GRANT SELECT ON view__ordenes TO role_ventas;
GRANT SELECT ON view__ordenes TO role_produccion;

-- Condición de cada estación de trabajo
CREATE OR REPLACE 
    DEFINER = role_view__condicion_estacion_trabajo
VIEW view__condicion_estacion_trabajo AS
    SELECT
        id_estacion_trabajo,
        nombre,
        condicion_funcionamiento 
    FROM EstacionesTrabajo
    ORDER BY condicion_funcionamiento DESC;
GRANT SELECT ON view__condicion_estacion_trabajo TO role_produccion;
GRANT SELECT ON view__condicion_estacion_trabajo TO role_mantenimiento;

-- Productos a ensamblar para completar ordenes pendientes o en proceso
CREATE OR REPLACE 
    DEFINER = role_view__productos_ensamblar_pendientes
VIEW view__productos_ensamblar_pendientes AS
    SELECT 
        OrdenesProductos.id_producto,
        Productos.nombre,
        SUM(OrdenesProductos.cantidad_unidades)-Productos.cantidad AS `cantidad_pendiente`
    FROM 
        OrdenesProductos
        LEFT JOIN Productos USING(id_producto)
    WHERE OrdenesProductos.estado = 'PENDIENTE' OR OrdenesProductos.estado = 'PROCESANDO'
    GROUP BY OrdenesProductos.id_producto
    HAVING 0 < `cantidad_pendiente`;
GRANT SELECT ON view__productos_ensamblar_pendientes TO role_almacen;
GRANT SELECT ON view__productos_ensamblar_pendientes TO role_produccion;
GRANT SELECT ON view__productos_ensamblar_pendientes TO role_view__carga_trabajo_estacion;

-- Productos por demanda
CREATE OR REPLACE 
    DEFINER = role_view__demanda_productos
VIEW view__demanda_productos AS
    SELECT 
        OrdenesProductos.id_producto,
        Productos.nombre,
        SUM(OrdenesProductos.cantidad_unidades) AS `demanda`
    FROM 
        OrdenesProductos
        LEFT JOIN Productos USING(id_producto)
    GROUP BY OrdenesProductos.id_producto
    ORDER BY demanda DESC;
GRANT SELECT ON view__demanda_productos TO role_ventas;
GRANT SELECT ON view__demanda_productos TO role_produccion;

-- Tiempo requerido para completar el ensamblaje de un producto
CREATE OR REPLACE 
    DEFINER = role_view__tiempo_ensamblaje
VIEW view__tiempo_ensamblaje AS
    SELECT
        EtapasProduccion.id_producto,
        Productos.nombre,
        SUM(EtapasProduccion.tiempo_completar_operacion) AS `tiempo_ensamblaje`
    FROM 
        EtapasProduccion
        LEFT JOIN Productos USING(id_producto)
    GROUP BY EtapasProduccion.id_producto
    ORDER BY `tiempo_ensamblaje`;
GRANT SELECT ON view__tiempo_ensamblaje TO role_almacen;
GRANT SELECT ON view__tiempo_ensamblaje TO role_produccion;

-- Productos que no se puede fabricar debido a que alguna de sus estaciones de trabajo no está funcionando
CREATE OR REPLACE 
    DEFINER = role_view__productos_sin_ensamblaje_posible
VIEW view__productos_sin_ensamblaje_posible AS
    SELECT 
        p.id_producto AS id_producto,
        e_t.id_estacion_trabajo AS id_estacion_trabajo,
        e_t.condicion_funcionamiento AS condicion_funcionamiento
    FROM 
        Productos AS p
        LEFT JOIN EtapasProduccion AS e_p USING(id_producto)
        LEFT JOIN EstacionesTrabajo AS e_t USING(id_estacion_trabajo)
    WHERE e_t.condicion_funcionamiento in ('FALLA', 'MANTENIMIENTO');
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_ventas;
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_produccion;
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_mantenimiento;
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_sp__producir_producto;

-- Carga de trabajo por estación
CREATE OR REPLACE 
    DEFINER = role_view__carga_trabajo_estacion
VIEW view__carga_trabajo_estacion AS
    SELECT 
        EtapasProduccion.id_estacion_trabajo,
        EstacionesTrabajo.nombre,
        SUM(EtapasProduccion.tiempo_completar_operacion*productos_pendientes.cantidad_pendiente) AS `carga_trabajo`
    FROM 
        view__productos_ensamblar_pendientes AS productos_pendientes
        LEFT JOIN EtapasProduccion USING(id_producto)
        LEFT JOIN EstacionesTrabajo USING(id_estacion_trabajo)
    GROUP BY EtapasProduccion.id_estacion_trabajo
    ORDER BY `carga_trabajo` DESC;
GRANT SELECT ON  view__carga_trabajo_estacion TO role_produccion;
GRANT SELECT ON  view__carga_trabajo_estacion TO role_mantenimiento;


--------------------
-- ETAPA 06: Definición de funciones de la Base de Datos.
--  
--------------------


--------------------
-- ETAPA 06: Población de tablas de `Ordenes` y `OrdenesProductos`.
--  Poblado de las tablas empleando el procedimiento almacenado `CrearOrden`
--  Los datos fueron escogidos de forma aleatoria usando `mimesis` y los datos previamente generados
--  El proceso completo en código se encuentra en la carpeta `./data` del proyecto
--------------------

CALL sp__CrearOrden('Pueblo Mercado', '2026-11-26', '[{"id_producto": 100754, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 16}, {"id_producto": 726072, "cantidad_unidades": 16}, {"id_producto": 922695, "cantidad_unidades": 10}, {"id_producto": 533991, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Garbina Abeyta', '2026-08-24', '[{"id_producto": 739969, "cantidad_unidades": 3}, {"id_producto": 922695, "cantidad_unidades": 15}, {"id_producto": 162962, "cantidad_unidades": 17}, {"id_producto": 531563, "cantidad_unidades": 6}, {"id_producto": 828965, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Allyce Gracia', '2026-08-04', '[{"id_producto": 184100, "cantidad_unidades": 17}, {"id_producto": 533991, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 14}, {"id_producto": 616123, "cantidad_unidades": 17}, {"id_producto": 610090, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Ruben Rascón', '2026-04-24', '[{"id_producto": 149345, "cantidad_unidades": 3}, {"id_producto": 181850, "cantidad_unidades": 13}, {"id_producto": 100754, "cantidad_unidades": 10}, {"id_producto": 535407, "cantidad_unidades": 8}, {"id_producto": 603739, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Dina Kanzaki', '2026-07-29', '[{"id_producto": 808211, "cantidad_unidades": 19}, {"id_producto": 922695, "cantidad_unidades": 19}, {"id_producto": 583731, "cantidad_unidades": 8}, {"id_producto": 697399, "cantidad_unidades": 6}, {"id_producto": 609074, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Severo Botello', '2026-05-26', '[{"id_producto": 181850, "cantidad_unidades": 6}, {"id_producto": 743103, "cantidad_unidades": 19}, {"id_producto": 569432, "cantidad_unidades": 13}, {"id_producto": 733497, "cantidad_unidades": 16}, {"id_producto": 227623, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Mannie Limón', '2026-02-20', '[{"id_producto": 722727, "cantidad_unidades": 11}, {"id_producto": 120276, "cantidad_unidades": 13}, {"id_producto": 603739, "cantidad_unidades": 9}, {"id_producto": 179398, "cantidad_unidades": 3}, {"id_producto": 967015, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Carmita Ureña', '2026-08-11', '[{"id_producto": 617885, "cantidad_unidades": 18}, {"id_producto": 916827, "cantidad_unidades": 13}, {"id_producto": 743103, "cantidad_unidades": 8}, {"id_producto": 886036, "cantidad_unidades": 18}, {"id_producto": 174536, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Elvira Montaño', '2026-06-29', '[{"id_producto": 616123, "cantidad_unidades": 19}, {"id_producto": 174536, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 9}, {"id_producto": 617885, "cantidad_unidades": 3}, {"id_producto": 743103, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Benigna Sánchez', '2026-10-13', '[{"id_producto": 328507, "cantidad_unidades": 13}, {"id_producto": 497296, "cantidad_unidades": 17}, {"id_producto": 531563, "cantidad_unidades": 16}, {"id_producto": 313886, "cantidad_unidades": 5}, {"id_producto": 120276, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Bibiana Echevarría', '2026-05-19', '[{"id_producto": 340702, "cantidad_unidades": 5}, {"id_producto": 241384, "cantidad_unidades": 10}, {"id_producto": 697399, "cantidad_unidades": 15}, {"id_producto": 181850, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Amalure Robles', '2026-05-22', '[{"id_producto": 739969, "cantidad_unidades": 16}, {"id_producto": 340702, "cantidad_unidades": 6}, {"id_producto": 497296, "cantidad_unidades": 10}, {"id_producto": 162962, "cantidad_unidades": 12}, {"id_producto": 743103, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Dolce Muñoz', '2026-11-14', '[{"id_producto": 179398, "cantidad_unidades": 16}, {"id_producto": 561036, "cantidad_unidades": 13}, {"id_producto": 184100, "cantidad_unidades": 3}, {"id_producto": 535407, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Julian Ocampo', '2026-09-13', '[{"id_producto": 603739, "cantidad_unidades": 15}, {"id_producto": 181850, "cantidad_unidades": 10}, {"id_producto": 924564, "cantidad_unidades": 19}, {"id_producto": 617885, "cantidad_unidades": 2}, {"id_producto": 241384, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Rufo Esquivel', '2026-11-07', '[{"id_producto": 924564, "cantidad_unidades": 5}, {"id_producto": 174536, "cantidad_unidades": 12}, {"id_producto": 313886, "cantidad_unidades": 10}, {"id_producto": 777155, "cantidad_unidades": 6}, {"id_producto": 603739, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Engracia Paz', '2026-07-03', '[{"id_producto": 931434, "cantidad_unidades": 8}, {"id_producto": 967015, "cantidad_unidades": 11}, {"id_producto": 300610, "cantidad_unidades": 16}, {"id_producto": 722727, "cantidad_unidades": 17}, {"id_producto": 916827, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Quique Barraza', '2026-10-21', '[{"id_producto": 777155, "cantidad_unidades": 13}, {"id_producto": 569432, "cantidad_unidades": 16}, {"id_producto": 174536, "cantidad_unidades": 6}, {"id_producto": 100754, "cantidad_unidades": 17}, {"id_producto": 181850, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Juan Quinta', '2026-10-31', '[{"id_producto": 149345, "cantidad_unidades": 9}, {"id_producto": 184778, "cantidad_unidades": 2}, {"id_producto": 561036, "cantidad_unidades": 9}, {"id_producto": 610090, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Estevon Raya', '2026-01-21', '[{"id_producto": 181850, "cantidad_unidades": 9}, {"id_producto": 533991, "cantidad_unidades": 10}, {"id_producto": 179398, "cantidad_unidades": 16}, {"id_producto": 561036, "cantidad_unidades": 3}, {"id_producto": 174536, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Eneas Carrero', '2026-02-14', '[{"id_producto": 278407, "cantidad_unidades": 19}, {"id_producto": 722070, "cantidad_unidades": 8}, {"id_producto": 120276, "cantidad_unidades": 3}, {"id_producto": 313886, "cantidad_unidades": 9}, {"id_producto": 650727, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Victoro Ponce', '2026-01-08', '[{"id_producto": 569432, "cantidad_unidades": 10}, {"id_producto": 922695, "cantidad_unidades": 17}, {"id_producto": 149345, "cantidad_unidades": 12}, {"id_producto": 227623, "cantidad_unidades": 7}, {"id_producto": 722070, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Belle Vélez', '2026-10-20', '[{"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 609074, "cantidad_unidades": 3}, {"id_producto": 192178, "cantidad_unidades": 4}, {"id_producto": 185673, "cantidad_unidades": 16}, {"id_producto": 179398, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Hermosa Tórrez', '2026-04-23', '[{"id_producto": 227623, "cantidad_unidades": 16}, {"id_producto": 181850, "cantidad_unidades": 2}, {"id_producto": 650727, "cantidad_unidades": 6}, {"id_producto": 340702, "cantidad_unidades": 16}, {"id_producto": 497296, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Teo Valentín', '2026-09-07', '[{"id_producto": 931434, "cantidad_unidades": 13}, {"id_producto": 722727, "cantidad_unidades": 17}, {"id_producto": 561036, "cantidad_unidades": 5}, {"id_producto": 739969, "cantidad_unidades": 15}, {"id_producto": 120276, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Xalvador Kanzaki', '2026-10-25', '[{"id_producto": 328507, "cantidad_unidades": 18}, {"id_producto": 616123, "cantidad_unidades": 13}, {"id_producto": 583731, "cantidad_unidades": 15}, {"id_producto": 571913, "cantidad_unidades": 10}, {"id_producto": 535407, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Aldonza Rivas', '2026-05-21', '[{"id_producto": 616123, "cantidad_unidades": 5}, {"id_producto": 967015, "cantidad_unidades": 14}, {"id_producto": 497296, "cantidad_unidades": 18}, {"id_producto": 100754, "cantidad_unidades": 19}, {"id_producto": 583731, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Damario Tamez', '2026-10-17', '[{"id_producto": 328507, "cantidad_unidades": 18}, {"id_producto": 120276, "cantidad_unidades": 17}, {"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 931434, "cantidad_unidades": 7}, {"id_producto": 497296, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Roldan Toledo', '2026-10-22', '[{"id_producto": 149345, "cantidad_unidades": 14}, {"id_producto": 739969, "cantidad_unidades": 10}, {"id_producto": 328507, "cantidad_unidades": 8}, {"id_producto": 697399, "cantidad_unidades": 7}, {"id_producto": 179398, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Estephanie Ibarra', '2026-05-30', '[{"id_producto": 162962, "cantidad_unidades": 11}, {"id_producto": 300610, "cantidad_unidades": 2}, {"id_producto": 328507, "cantidad_unidades": 3}, {"id_producto": 662099, "cantidad_unidades": 8}, {"id_producto": 569432, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Mano Macías', '2026-01-17', '[{"id_producto": 616123, "cantidad_unidades": 2}, {"id_producto": 610090, "cantidad_unidades": 16}, {"id_producto": 227623, "cantidad_unidades": 13}, {"id_producto": 922695, "cantidad_unidades": 7}, {"id_producto": 497296, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Dreena Puga', '2026-03-30', '[{"id_producto": 886036, "cantidad_unidades": 6}, {"id_producto": 609074, "cantidad_unidades": 15}, {"id_producto": 733497, "cantidad_unidades": 17}, {"id_producto": 328507, "cantidad_unidades": 17}, {"id_producto": 617885, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Teyo Hernández', '2026-11-09', '[{"id_producto": 497296, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 2}, {"id_producto": 227623, "cantidad_unidades": 18}, {"id_producto": 313886, "cantidad_unidades": 7}, {"id_producto": 531563, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Abund Tamayo', '2026-08-11', '[{"id_producto": 571913, "cantidad_unidades": 6}, {"id_producto": 650727, "cantidad_unidades": 5}, {"id_producto": 513560, "cantidad_unidades": 17}, {"id_producto": 916827, "cantidad_unidades": 10}, {"id_producto": 535407, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Clementina Lemus', '2026-09-16', '[{"id_producto": 922695, "cantidad_unidades": 4}, {"id_producto": 886036, "cantidad_unidades": 6}, {"id_producto": 571913, "cantidad_unidades": 7}, {"id_producto": 617885, "cantidad_unidades": 12}, {"id_producto": 967015, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Silverio Navarrete', '2026-10-29', '[{"id_producto": 743103, "cantidad_unidades": 6}, {"id_producto": 722070, "cantidad_unidades": 6}, {"id_producto": 535407, "cantidad_unidades": 6}, {"id_producto": 192178, "cantidad_unidades": 2}, {"id_producto": 533991, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Cesaro Leyva', '2026-05-02', '[{"id_producto": 313886, "cantidad_unidades": 8}, {"id_producto": 513560, "cantidad_unidades": 2}, {"id_producto": 610090, "cantidad_unidades": 9}, {"id_producto": 967015, "cantidad_unidades": 4}, {"id_producto": 733497, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Eli Quiñones', '2026-10-14', '[{"id_producto": 340702, "cantidad_unidades": 6}, {"id_producto": 241384, "cantidad_unidades": 16}, {"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 726072, "cantidad_unidades": 16}, {"id_producto": 610090, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Ramirez Adame', '2026-06-02', '[{"id_producto": 184100, "cantidad_unidades": 16}, {"id_producto": 916827, "cantidad_unidades": 4}, {"id_producto": 185673, "cantidad_unidades": 6}, {"id_producto": 535407, "cantidad_unidades": 13}, {"id_producto": 278407, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Celesta Pérez', '2026-11-03', '[{"id_producto": 184778, "cantidad_unidades": 13}, {"id_producto": 497296, "cantidad_unidades": 4}, {"id_producto": 726072, "cantidad_unidades": 19}, {"id_producto": 739969, "cantidad_unidades": 19}, {"id_producto": 241384, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Tauro Paredes', '2026-06-29', '[{"id_producto": 616123, "cantidad_unidades": 2}, {"id_producto": 571913, "cantidad_unidades": 17}, {"id_producto": 777155, "cantidad_unidades": 18}, {"id_producto": 916827, "cantidad_unidades": 17}, {"id_producto": 278407, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Dalila Sisneros', '2026-10-16', '[{"id_producto": 609074, "cantidad_unidades": 15}, {"id_producto": 603739, "cantidad_unidades": 15}, {"id_producto": 184778, "cantidad_unidades": 19}, {"id_producto": 227623, "cantidad_unidades": 18}, {"id_producto": 931434, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Bryssa Jimínez', '2026-11-01', '[{"id_producto": 609074, "cantidad_unidades": 10}, {"id_producto": 227623, "cantidad_unidades": 13}, {"id_producto": 617885, "cantidad_unidades": 4}, {"id_producto": 571913, "cantidad_unidades": 16}, {"id_producto": 924564, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Alegria Centeno', '2026-06-16', '[{"id_producto": 743103, "cantidad_unidades": 4}, {"id_producto": 184778, "cantidad_unidades": 11}, {"id_producto": 149345, "cantidad_unidades": 4}, {"id_producto": 808211, "cantidad_unidades": 19}, {"id_producto": 533991, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Hernandez Montemayor', '2026-08-14', '[{"id_producto": 617885, "cantidad_unidades": 12}, {"id_producto": 497296, "cantidad_unidades": 11}, {"id_producto": 184778, "cantidad_unidades": 11}, {"id_producto": 278407, "cantidad_unidades": 11}, {"id_producto": 610090, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Coleta Escamilla', '2026-09-19', '[{"id_producto": 192178, "cantidad_unidades": 18}, {"id_producto": 916827, "cantidad_unidades": 10}, {"id_producto": 531563, "cantidad_unidades": 5}, {"id_producto": 886036, "cantidad_unidades": 3}, {"id_producto": 184100, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Criston Holguín', '2026-05-09', '[{"id_producto": 916827, "cantidad_unidades": 3}, {"id_producto": 513560, "cantidad_unidades": 19}, {"id_producto": 828965, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 9}, {"id_producto": 241384, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Chrisanne Banda', '2026-02-05', '[{"id_producto": 697399, "cantidad_unidades": 19}, {"id_producto": 886036, "cantidad_unidades": 2}, {"id_producto": 227623, "cantidad_unidades": 3}, {"id_producto": 617885, "cantidad_unidades": 10}, {"id_producto": 610090, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Armanda Arce', '2026-06-26', '[{"id_producto": 185673, "cantidad_unidades": 16}, {"id_producto": 662099, "cantidad_unidades": 11}, {"id_producto": 162962, "cantidad_unidades": 6}, {"id_producto": 184778, "cantidad_unidades": 13}, {"id_producto": 828965, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Pirro Rael', '2026-06-14', '[{"id_producto": 184100, "cantidad_unidades": 3}, {"id_producto": 739969, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 13}, {"id_producto": 722727, "cantidad_unidades": 7}, {"id_producto": 278407, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Teyo Archuleta', '2026-01-05', '[{"id_producto": 184778, "cantidad_unidades": 18}, {"id_producto": 241384, "cantidad_unidades": 12}, {"id_producto": 697399, "cantidad_unidades": 2}, {"id_producto": 278407, "cantidad_unidades": 17}, {"id_producto": 743103, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Renaldo Pacheco', '2026-08-26', '[{"id_producto": 924564, "cantidad_unidades": 4}, {"id_producto": 184100, "cantidad_unidades": 18}, {"id_producto": 149345, "cantidad_unidades": 17}, {"id_producto": 313886, "cantidad_unidades": 17}, {"id_producto": 227623, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Sebastiano Krauel natera', '2026-02-21', '[{"id_producto": 743103, "cantidad_unidades": 17}, {"id_producto": 571913, "cantidad_unidades": 17}, {"id_producto": 162962, "cantidad_unidades": 15}, {"id_producto": 569432, "cantidad_unidades": 16}, {"id_producto": 924564, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Xalbador Dueñas', '2026-04-27', '[{"id_producto": 227623, "cantidad_unidades": 7}, {"id_producto": 162962, "cantidad_unidades": 9}, {"id_producto": 603739, "cantidad_unidades": 8}, {"id_producto": 300610, "cantidad_unidades": 13}, {"id_producto": 583731, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Pirro Rosario', '2026-03-26', '[{"id_producto": 100754, "cantidad_unidades": 17}, {"id_producto": 181850, "cantidad_unidades": 18}, {"id_producto": 241384, "cantidad_unidades": 12}, {"id_producto": 184778, "cantidad_unidades": 8}, {"id_producto": 533991, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Mauricio Barragán', '2026-04-22', '[{"id_producto": 916827, "cantidad_unidades": 18}, {"id_producto": 535407, "cantidad_unidades": 3}, {"id_producto": 722727, "cantidad_unidades": 8}, {"id_producto": 610090, "cantidad_unidades": 7}, {"id_producto": 278407, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Adella Nevárez', '2026-03-31', '[{"id_producto": 179398, "cantidad_unidades": 19}, {"id_producto": 726072, "cantidad_unidades": 15}, {"id_producto": 149345, "cantidad_unidades": 5}, {"id_producto": 916827, "cantidad_unidades": 6}, {"id_producto": 886036, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Gustavo Vergara', '2026-03-10', '[{"id_producto": 603739, "cantidad_unidades": 17}, {"id_producto": 924564, "cantidad_unidades": 17}, {"id_producto": 650727, "cantidad_unidades": 2}, {"id_producto": 184100, "cantidad_unidades": 17}, {"id_producto": 828965, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Ginebra Lucero', '2026-11-23', '[{"id_producto": 120276, "cantidad_unidades": 18}, {"id_producto": 313886, "cantidad_unidades": 15}, {"id_producto": 662099, "cantidad_unidades": 19}, {"id_producto": 184100, "cantidad_unidades": 10}, {"id_producto": 174536, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Anunciacion Anguiano', '2026-06-30', '[{"id_producto": 120276, "cantidad_unidades": 19}, {"id_producto": 662099, "cantidad_unidades": 6}, {"id_producto": 583731, "cantidad_unidades": 17}, {"id_producto": 100754, "cantidad_unidades": 3}, {"id_producto": 313886, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Jovian Salas', '2026-04-21', '[{"id_producto": 179398, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 11}, {"id_producto": 617885, "cantidad_unidades": 16}, {"id_producto": 328507, "cantidad_unidades": 4}, {"id_producto": 100754, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Romano Dávila', '2026-09-03', '[{"id_producto": 916827, "cantidad_unidades": 14}, {"id_producto": 571913, "cantidad_unidades": 16}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 808211, "cantidad_unidades": 14}, {"id_producto": 241384, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Mauro Alva', '2026-01-23', '[{"id_producto": 149345, "cantidad_unidades": 18}, {"id_producto": 616123, "cantidad_unidades": 2}, {"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 174536, "cantidad_unidades": 18}, {"id_producto": 609074, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Camila Villegas', '2026-01-26', '[{"id_producto": 278407, "cantidad_unidades": 18}, {"id_producto": 571913, "cantidad_unidades": 9}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 184778, "cantidad_unidades": 19}, {"id_producto": 179398, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Evarado Xana', '2026-11-01', '[{"id_producto": 617885, "cantidad_unidades": 6}, {"id_producto": 610090, "cantidad_unidades": 13}, {"id_producto": 192178, "cantidad_unidades": 6}, {"id_producto": 185673, "cantidad_unidades": 19}, {"id_producto": 184100, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Placido Guajardo', '2026-10-20', '[{"id_producto": 531563, "cantidad_unidades": 5}, {"id_producto": 603739, "cantidad_unidades": 9}, {"id_producto": 726072, "cantidad_unidades": 2}, {"id_producto": 571913, "cantidad_unidades": 3}, {"id_producto": 617885, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Filipa Mateo', '2026-06-28', '[{"id_producto": 561036, "cantidad_unidades": 13}, {"id_producto": 583731, "cantidad_unidades": 16}, {"id_producto": 931434, "cantidad_unidades": 6}, {"id_producto": 603739, "cantidad_unidades": 6}, {"id_producto": 743103, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Victor Jiménez', '2026-04-29', '[{"id_producto": 583731, "cantidad_unidades": 6}, {"id_producto": 313886, "cantidad_unidades": 19}, {"id_producto": 120276, "cantidad_unidades": 19}, {"id_producto": 571913, "cantidad_unidades": 18}, {"id_producto": 967015, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Galeno Rolón', '2026-02-14', '[{"id_producto": 185673, "cantidad_unidades": 5}, {"id_producto": 278407, "cantidad_unidades": 8}, {"id_producto": 828965, "cantidad_unidades": 3}, {"id_producto": 886036, "cantidad_unidades": 5}, {"id_producto": 120276, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Abel Gastélum', '2026-09-01', '[{"id_producto": 531563, "cantidad_unidades": 7}, {"id_producto": 227623, "cantidad_unidades": 13}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 697399, "cantidad_unidades": 14}, {"id_producto": 828965, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Aurkena Heredia', '2026-05-21', '[{"id_producto": 610090, "cantidad_unidades": 14}, {"id_producto": 497296, "cantidad_unidades": 7}, {"id_producto": 616123, "cantidad_unidades": 13}, {"id_producto": 603739, "cantidad_unidades": 16}, {"id_producto": 733497, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Miguel Marrero', '2026-04-21', '[{"id_producto": 278407, "cantidad_unidades": 2}, {"id_producto": 916827, "cantidad_unidades": 16}, {"id_producto": 328507, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 15}, {"id_producto": 617885, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Everardo Zamudio', '2026-08-23', '[{"id_producto": 931434, "cantidad_unidades": 9}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 571913, "cantidad_unidades": 11}, {"id_producto": 617885, "cantidad_unidades": 17}, {"id_producto": 192178, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Fonda Otero', '2026-03-27', '[{"id_producto": 184100, "cantidad_unidades": 18}, {"id_producto": 181850, "cantidad_unidades": 5}, {"id_producto": 733497, "cantidad_unidades": 4}, {"id_producto": 916827, "cantidad_unidades": 14}, {"id_producto": 609074, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Cirilo Tórrez', '2026-04-10', '[{"id_producto": 561036, "cantidad_unidades": 4}, {"id_producto": 533991, "cantidad_unidades": 6}, {"id_producto": 609074, "cantidad_unidades": 11}, {"id_producto": 931434, "cantidad_unidades": 6}, {"id_producto": 583731, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Franco Jaimes', '2026-09-08', '[{"id_producto": 241384, "cantidad_unidades": 10}, {"id_producto": 886036, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 12}, {"id_producto": 931434, "cantidad_unidades": 4}, {"id_producto": 617885, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Palben Paredes', '2026-01-08', '[{"id_producto": 313886, "cantidad_unidades": 18}, {"id_producto": 149345, "cantidad_unidades": 9}, {"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 179398, "cantidad_unidades": 9}, {"id_producto": 916827, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Heloise Vigil', '2026-04-09', '[{"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 569432, "cantidad_unidades": 10}, {"id_producto": 184100, "cantidad_unidades": 10}, {"id_producto": 300610, "cantidad_unidades": 11}, {"id_producto": 650727, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Marcos Flores', '2026-09-23', '[{"id_producto": 184778, "cantidad_unidades": 12}, {"id_producto": 610090, "cantidad_unidades": 16}, {"id_producto": 886036, "cantidad_unidades": 10}, {"id_producto": 340702, "cantidad_unidades": 18}, {"id_producto": 739969, "cantidad_unidades": 9}]', @id_orden);
CALL sp__CrearOrden('Garbina Armijo', '2026-01-23', '[{"id_producto": 227623, "cantidad_unidades": 14}, {"id_producto": 179398, "cantidad_unidades": 18}, {"id_producto": 722070, "cantidad_unidades": 11}, {"id_producto": 149345, "cantidad_unidades": 5}, {"id_producto": 722727, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Tohias Benavides', '2026-02-08', '[{"id_producto": 535407, "cantidad_unidades": 4}, {"id_producto": 609074, "cantidad_unidades": 19}, {"id_producto": 777155, "cantidad_unidades": 14}, {"id_producto": 328507, "cantidad_unidades": 7}, {"id_producto": 179398, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Brissa Alcaraz', '2026-05-14', '[{"id_producto": 697399, "cantidad_unidades": 19}, {"id_producto": 192178, "cantidad_unidades": 11}, {"id_producto": 828965, "cantidad_unidades": 18}, {"id_producto": 733497, "cantidad_unidades": 8}, {"id_producto": 162962, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Chavelle Zarate', '2026-02-26', '[{"id_producto": 162962, "cantidad_unidades": 17}, {"id_producto": 149345, "cantidad_unidades": 14}, {"id_producto": 227623, "cantidad_unidades": 12}, {"id_producto": 610090, "cantidad_unidades": 2}, {"id_producto": 583731, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Xavier Kranz sans', '2026-05-09', '[{"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 179398, "cantidad_unidades": 14}, {"id_producto": 808211, "cantidad_unidades": 2}, {"id_producto": 583731, "cantidad_unidades": 10}, {"id_producto": 241384, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Orland Rivera', '2026-10-15', '[{"id_producto": 531563, "cantidad_unidades": 3}, {"id_producto": 149345, "cantidad_unidades": 4}, {"id_producto": 120276, "cantidad_unidades": 17}, {"id_producto": 650727, "cantidad_unidades": 8}, {"id_producto": 616123, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Teodoro Gaona', '2026-10-29', '[{"id_producto": 924564, "cantidad_unidades": 8}, {"id_producto": 617885, "cantidad_unidades": 11}, {"id_producto": 571913, "cantidad_unidades": 11}, {"id_producto": 583731, "cantidad_unidades": 19}, {"id_producto": 184778, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Nicanor Fajardo', '2026-09-07', '[{"id_producto": 531563, "cantidad_unidades": 12}, {"id_producto": 616123, "cantidad_unidades": 5}, {"id_producto": 743103, "cantidad_unidades": 4}, {"id_producto": 722070, "cantidad_unidades": 8}, {"id_producto": 650727, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Alfreda Flórez', '2026-11-03', '[{"id_producto": 241384, "cantidad_unidades": 11}, {"id_producto": 603739, "cantidad_unidades": 6}, {"id_producto": 184100, "cantidad_unidades": 8}, {"id_producto": 922695, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Dina Escamilla', '2026-05-26', '[{"id_producto": 617885, "cantidad_unidades": 17}, {"id_producto": 497296, "cantidad_unidades": 7}, {"id_producto": 313886, "cantidad_unidades": 6}, {"id_producto": 179398, "cantidad_unidades": 3}, {"id_producto": 328507, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Alfredo Véliz', '2026-08-12', '[{"id_producto": 278407, "cantidad_unidades": 7}, {"id_producto": 916827, "cantidad_unidades": 13}, {"id_producto": 162962, "cantidad_unidades": 16}, {"id_producto": 184778, "cantidad_unidades": 2}, {"id_producto": 967015, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Toli Ayala', '2026-05-20', '[{"id_producto": 739969, "cantidad_unidades": 8}, {"id_producto": 916827, "cantidad_unidades": 5}, {"id_producto": 328507, "cantidad_unidades": 13}, {"id_producto": 184100, "cantidad_unidades": 15}, {"id_producto": 227623, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Rico Zayas', '2026-10-17', '[{"id_producto": 313886, "cantidad_unidades": 17}, {"id_producto": 227623, "cantidad_unidades": 6}, {"id_producto": 569432, "cantidad_unidades": 2}, {"id_producto": 828965, "cantidad_unidades": 15}, {"id_producto": 650727, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Adoracion Araña', '2026-10-07', '[{"id_producto": 617885, "cantidad_unidades": 4}, {"id_producto": 733497, "cantidad_unidades": 19}, {"id_producto": 497296, "cantidad_unidades": 11}, {"id_producto": 185673, "cantidad_unidades": 17}, {"id_producto": 149345, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Miguel Quezada', '2026-09-19', '[{"id_producto": 569432, "cantidad_unidades": 3}, {"id_producto": 181850, "cantidad_unidades": 11}, {"id_producto": 743103, "cantidad_unidades": 2}, {"id_producto": 184778, "cantidad_unidades": 8}, {"id_producto": 583731, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Galtero Krauel natera', '2026-02-07', '[{"id_producto": 726072, "cantidad_unidades": 14}, {"id_producto": 583731, "cantidad_unidades": 14}, {"id_producto": 603739, "cantidad_unidades": 15}, {"id_producto": 609074, "cantidad_unidades": 16}, {"id_producto": 610090, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Salbatore Verdugo', '2026-08-07', '[{"id_producto": 181850, "cantidad_unidades": 15}, {"id_producto": 916827, "cantidad_unidades": 4}, {"id_producto": 120276, "cantidad_unidades": 3}, {"id_producto": 650727, "cantidad_unidades": 15}, {"id_producto": 886036, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Alameda Esparza', '2026-02-21', '[{"id_producto": 241384, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 9}, {"id_producto": 924564, "cantidad_unidades": 7}, {"id_producto": 650727, "cantidad_unidades": 8}, {"id_producto": 571913, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Victorino Lomeli', '2026-01-05', '[{"id_producto": 192178, "cantidad_unidades": 18}, {"id_producto": 610090, "cantidad_unidades": 10}, {"id_producto": 340702, "cantidad_unidades": 19}, {"id_producto": 569432, "cantidad_unidades": 3}, {"id_producto": 662099, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Carlita Estrada', '2026-08-17', '[{"id_producto": 184778, "cantidad_unidades": 19}, {"id_producto": 571913, "cantidad_unidades": 6}, {"id_producto": 922695, "cantidad_unidades": 5}, {"id_producto": 583731, "cantidad_unidades": 5}, {"id_producto": 241384, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Eleanora Suárez', '2026-01-02', '[{"id_producto": 610090, "cantidad_unidades": 13}, {"id_producto": 535407, "cantidad_unidades": 9}, {"id_producto": 916827, "cantidad_unidades": 15}, {"id_producto": 184100, "cantidad_unidades": 2}, {"id_producto": 603739, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Reyes Rosas', '2026-09-16', '[{"id_producto": 533991, "cantidad_unidades": 17}, {"id_producto": 616123, "cantidad_unidades": 6}, {"id_producto": 583731, "cantidad_unidades": 19}, {"id_producto": 726072, "cantidad_unidades": 4}, {"id_producto": 179398, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Felippe Castellanos', '2026-05-27', '[{"id_producto": 300610, "cantidad_unidades": 7}, {"id_producto": 313886, "cantidad_unidades": 7}, {"id_producto": 241384, "cantidad_unidades": 7}, {"id_producto": 662099, "cantidad_unidades": 5}, {"id_producto": 924564, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Victorio Yáñez', '2026-09-08', '[{"id_producto": 227623, "cantidad_unidades": 16}, {"id_producto": 497296, "cantidad_unidades": 7}, {"id_producto": 149345, "cantidad_unidades": 8}, {"id_producto": 617885, "cantidad_unidades": 6}, {"id_producto": 533991, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Platon Jaramillo', '2026-01-07', '[{"id_producto": 722070, "cantidad_unidades": 2}, {"id_producto": 328507, "cantidad_unidades": 8}, {"id_producto": 241384, "cantidad_unidades": 7}, {"id_producto": 722727, "cantidad_unidades": 9}, {"id_producto": 278407, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Iliana Guajardo', '2026-06-25', '[{"id_producto": 808211, "cantidad_unidades": 12}, {"id_producto": 886036, "cantidad_unidades": 17}, {"id_producto": 828965, "cantidad_unidades": 10}, {"id_producto": 922695, "cantidad_unidades": 4}, {"id_producto": 184778, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Alfonsa Nava', '2026-06-07', '[{"id_producto": 184100, "cantidad_unidades": 11}, {"id_producto": 497296, "cantidad_unidades": 3}, {"id_producto": 603739, "cantidad_unidades": 9}, {"id_producto": 181850, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Agnes Villaseñor', '2026-10-19', '[{"id_producto": 571913, "cantidad_unidades": 6}, {"id_producto": 739969, "cantidad_unidades": 10}, {"id_producto": 569432, "cantidad_unidades": 3}, {"id_producto": 662099, "cantidad_unidades": 4}, {"id_producto": 924564, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Damita Pagan', '2026-11-28', '[{"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 886036, "cantidad_unidades": 7}, {"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 149345, "cantidad_unidades": 14}, {"id_producto": 328507, "cantidad_unidades": 9}]', @id_orden);
CALL sp__CrearOrden('Nemesio Yanes', '2026-04-05', '[{"id_producto": 967015, "cantidad_unidades": 17}, {"id_producto": 886036, "cantidad_unidades": 14}, {"id_producto": 184778, "cantidad_unidades": 15}, {"id_producto": 733497, "cantidad_unidades": 15}, {"id_producto": 569432, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Patrido Rentería', '2026-11-26', '[{"id_producto": 726072, "cantidad_unidades": 16}, {"id_producto": 192178, "cantidad_unidades": 16}, {"id_producto": 924564, "cantidad_unidades": 17}, {"id_producto": 179398, "cantidad_unidades": 17}, {"id_producto": 617885, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Beinvenido Elizondo', '2026-11-24', '[{"id_producto": 179398, "cantidad_unidades": 14}, {"id_producto": 100754, "cantidad_unidades": 17}, {"id_producto": 184778, "cantidad_unidades": 18}, {"id_producto": 120276, "cantidad_unidades": 13}, {"id_producto": 777155, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Turi Leal', '2026-01-12', '[{"id_producto": 922695, "cantidad_unidades": 19}, {"id_producto": 583731, "cantidad_unidades": 12}, {"id_producto": 697399, "cantidad_unidades": 15}, {"id_producto": 328507, "cantidad_unidades": 7}, {"id_producto": 722727, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Timoteo Valenzuela', '2026-05-03', '[{"id_producto": 650727, "cantidad_unidades": 13}, {"id_producto": 192178, "cantidad_unidades": 11}, {"id_producto": 722070, "cantidad_unidades": 12}, {"id_producto": 662099, "cantidad_unidades": 19}, {"id_producto": 179398, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Cipriana Gamez', '2026-10-13', '[{"id_producto": 617885, "cantidad_unidades": 17}, {"id_producto": 733497, "cantidad_unidades": 12}, {"id_producto": 241384, "cantidad_unidades": 6}, {"id_producto": 886036, "cantidad_unidades": 4}, {"id_producto": 181850, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Aldona Madrid', '2026-11-26', '[{"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 967015, "cantidad_unidades": 13}, {"id_producto": 192178, "cantidad_unidades": 7}, {"id_producto": 149345, "cantidad_unidades": 18}, {"id_producto": 185673, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Felisa Castro', '2026-08-15', '[{"id_producto": 181850, "cantidad_unidades": 19}, {"id_producto": 184778, "cantidad_unidades": 11}, {"id_producto": 561036, "cantidad_unidades": 3}, {"id_producto": 149345, "cantidad_unidades": 19}, {"id_producto": 609074, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Ginebra Espinosa', '2026-09-21', '[{"id_producto": 278407, "cantidad_unidades": 3}, {"id_producto": 777155, "cantidad_unidades": 19}, {"id_producto": 149345, "cantidad_unidades": 8}, {"id_producto": 967015, "cantidad_unidades": 2}, {"id_producto": 733497, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Raimundo Griego', '2026-10-16', '[{"id_producto": 181850, "cantidad_unidades": 19}, {"id_producto": 278407, "cantidad_unidades": 18}, {"id_producto": 120276, "cantidad_unidades": 18}, {"id_producto": 739969, "cantidad_unidades": 14}, {"id_producto": 513560, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Esme Godoy', '2026-01-07', '[{"id_producto": 722070, "cantidad_unidades": 9}, {"id_producto": 922695, "cantidad_unidades": 16}, {"id_producto": 533991, "cantidad_unidades": 11}, {"id_producto": 650727, "cantidad_unidades": 6}, {"id_producto": 278407, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Lazaro Saldivar', '2026-05-28', '[{"id_producto": 278407, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 6}, {"id_producto": 733497, "cantidad_unidades": 10}, {"id_producto": 571913, "cantidad_unidades": 9}, {"id_producto": 497296, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Alyss Yami', '2026-10-13', '[{"id_producto": 617885, "cantidad_unidades": 8}, {"id_producto": 886036, "cantidad_unidades": 11}, {"id_producto": 610090, "cantidad_unidades": 7}, {"id_producto": 603739, "cantidad_unidades": 13}, {"id_producto": 609074, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Frasco Puga', '2026-04-21', '[{"id_producto": 616123, "cantidad_unidades": 11}, {"id_producto": 162962, "cantidad_unidades": 2}, {"id_producto": 650727, "cantidad_unidades": 19}, {"id_producto": 697399, "cantidad_unidades": 5}, {"id_producto": 561036, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Ramone Haro', '2026-01-24', '[{"id_producto": 184778, "cantidad_unidades": 14}, {"id_producto": 185673, "cantidad_unidades": 13}, {"id_producto": 697399, "cantidad_unidades": 7}, {"id_producto": 313886, "cantidad_unidades": 3}, {"id_producto": 616123, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Danita Olmos', '2026-06-30', '[{"id_producto": 569432, "cantidad_unidades": 8}, {"id_producto": 617885, "cantidad_unidades": 5}, {"id_producto": 924564, "cantidad_unidades": 9}, {"id_producto": 697399, "cantidad_unidades": 2}, {"id_producto": 726072, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Celestina Laureano', '2026-08-25', '[{"id_producto": 828965, "cantidad_unidades": 7}, {"id_producto": 181850, "cantidad_unidades": 9}, {"id_producto": 616123, "cantidad_unidades": 14}, {"id_producto": 924564, "cantidad_unidades": 19}, {"id_producto": 610090, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Ismael Bétancourt', '2026-04-22', '[{"id_producto": 808211, "cantidad_unidades": 5}, {"id_producto": 922695, "cantidad_unidades": 4}, {"id_producto": 184778, "cantidad_unidades": 9}, {"id_producto": 328507, "cantidad_unidades": 16}, {"id_producto": 162962, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Raimundo Bustos', '2026-08-21', '[{"id_producto": 149345, "cantidad_unidades": 2}, {"id_producto": 808211, "cantidad_unidades": 13}, {"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 184100, "cantidad_unidades": 3}, {"id_producto": 278407, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Bryssa Lovato', '2026-10-08', '[{"id_producto": 697399, "cantidad_unidades": 14}, {"id_producto": 808211, "cantidad_unidades": 13}, {"id_producto": 241384, "cantidad_unidades": 17}, {"id_producto": 100754, "cantidad_unidades": 10}, {"id_producto": 313886, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Alvarita Escobedo', '2026-03-28', '[{"id_producto": 100754, "cantidad_unidades": 16}, {"id_producto": 886036, "cantidad_unidades": 14}, {"id_producto": 617885, "cantidad_unidades": 5}, {"id_producto": 610090, "cantidad_unidades": 3}, {"id_producto": 278407, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Gualterio Santiago', '2026-05-29', '[{"id_producto": 603739, "cantidad_unidades": 3}, {"id_producto": 179398, "cantidad_unidades": 17}, {"id_producto": 162962, "cantidad_unidades": 18}, {"id_producto": 561036, "cantidad_unidades": 9}, {"id_producto": 278407, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Constanza Covarrubias', '2026-03-22', '[{"id_producto": 922695, "cantidad_unidades": 13}, {"id_producto": 617885, "cantidad_unidades": 19}, {"id_producto": 697399, "cantidad_unidades": 14}, {"id_producto": 513560, "cantidad_unidades": 18}, {"id_producto": 185673, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Calida Estévez', '2026-06-30', '[{"id_producto": 916827, "cantidad_unidades": 16}, {"id_producto": 931434, "cantidad_unidades": 5}, {"id_producto": 185673, "cantidad_unidades": 2}, {"id_producto": 340702, "cantidad_unidades": 8}, {"id_producto": 531563, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Felisa Vega', '2026-07-16', '[{"id_producto": 828965, "cantidad_unidades": 11}, {"id_producto": 278407, "cantidad_unidades": 18}, {"id_producto": 227623, "cantidad_unidades": 3}, {"id_producto": 531563, "cantidad_unidades": 14}, {"id_producto": 120276, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Mani Parra', '2026-05-08', '[{"id_producto": 561036, "cantidad_unidades": 10}, {"id_producto": 497296, "cantidad_unidades": 2}, {"id_producto": 886036, "cantidad_unidades": 7}, {"id_producto": 808211, "cantidad_unidades": 10}, {"id_producto": 777155, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Carlos Franco', '2026-02-04', '[{"id_producto": 162962, "cantidad_unidades": 6}, {"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 922695, "cantidad_unidades": 9}, {"id_producto": 497296, "cantidad_unidades": 4}, {"id_producto": 531563, "cantidad_unidades": 9}]', @id_orden);
CALL sp__CrearOrden('Concepcion Alejandro', '2026-05-10', '[{"id_producto": 924564, "cantidad_unidades": 14}, {"id_producto": 650727, "cantidad_unidades": 12}, {"id_producto": 533991, "cantidad_unidades": 8}, {"id_producto": 184778, "cantidad_unidades": 8}, {"id_producto": 149345, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Miguel Aguayo', '2026-09-28', '[{"id_producto": 931434, "cantidad_unidades": 11}, {"id_producto": 743103, "cantidad_unidades": 7}, {"id_producto": 162962, "cantidad_unidades": 18}, {"id_producto": 722727, "cantidad_unidades": 19}, {"id_producto": 184778, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Aureliana Jaramillo', '2026-03-29', '[{"id_producto": 241384, "cantidad_unidades": 8}, {"id_producto": 739969, "cantidad_unidades": 15}, {"id_producto": 828965, "cantidad_unidades": 15}, {"id_producto": 733497, "cantidad_unidades": 2}, {"id_producto": 722727, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Roberto Quintero de la cruz', '2026-02-07', '[{"id_producto": 531563, "cantidad_unidades": 3}, {"id_producto": 569432, "cantidad_unidades": 13}, {"id_producto": 808211, "cantidad_unidades": 14}, {"id_producto": 179398, "cantidad_unidades": 5}, {"id_producto": 886036, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Elvira Gracia', '2026-06-29', '[{"id_producto": 535407, "cantidad_unidades": 18}, {"id_producto": 227623, "cantidad_unidades": 19}, {"id_producto": 924564, "cantidad_unidades": 11}, {"id_producto": 739969, "cantidad_unidades": 19}, {"id_producto": 162962, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Elvio Morales', '2026-07-06', '[{"id_producto": 100754, "cantidad_unidades": 4}, {"id_producto": 931434, "cantidad_unidades": 15}, {"id_producto": 569432, "cantidad_unidades": 10}, {"id_producto": 571913, "cantidad_unidades": 10}, {"id_producto": 149345, "cantidad_unidades": 3}]', @id_orden);


--------------------
-- ETAPA 07: Procedimiento almacenados de la Base de Datos.
--  Los procedimientos tienen el propósito de insertar datos de forma integra
--  Adicional, se le proporciona los privilegios de ejecución a roles y usuarios específicos
--------------------

-- Procedimiento para crear una nueva orden dada una lista de productos. 
-- Devuelve el ID de la orden creada
DELIMITER //
CREATE OR REPLACE 
    DEFINER = role_sp__crear_ordenes 
PROCEDURE sp__CrearOrden (
    IN _comprador VARCHAR(256),
    IN _fecha_peticion DATE,
    IN _productos JSON,
    OUT _id_orden UUID
)
BEGIN 
    DECLARE _total DECIMAL(16,2);

    SET _id_orden = UUID_v7();

    IF _fecha_peticion IS NULL THEN
        SET _fecha_peticion = CURDATE();
    END IF;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_OrdenesProductos (
        id_orden UUID,
        id_producto INT,
        cantidad_unidades INT,
        subtotal DECIMAL(13,2)
    );

    INSERT INTO temp_OrdenesProductos (id_orden, id_producto, cantidad_unidades, subtotal)
    SELECT 
        _id_orden,
        _orden.id_producto,
        _orden.cantidad_unidades,
        _orden.cantidad_unidades*Productos.precio_unidad
    FROM JSON_TABLE(
        _productos,
        '$[*]' COLUMNS (
            id_producto INT PATH '$.id_producto',
            cantidad_unidades INT PATH '$.cantidad_unidades'
        )
    ) AS _orden
    LEFT JOIN Productos USING (id_producto);

    SELECT SUM(subtotal) INTO _total FROM temp_OrdenesProductos;
    
    IF _total IS NULL THEN
        SET _id_orden = NULL;
    ELSE 
        START TRANSACTION;
        INSERT INTO Ordenes (id_orden, fecha_peticion, comprador, total) 
        VALUES (_id_orden, _fecha_peticion, _comprador, _total);

        INSERT INTO OrdenesProductos (id_orden, id_producto, cantidad_unidades, subtotal)
        SELECT id_orden, id_producto, cantidad_unidades, subtotal FROM temp_OrdenesProductos;
        COMMIT;
    END IF;
    DROP TEMPORARY TABLE IF EXISTS temp_OrdenesProductos;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__CrearOrden TO role_sp__crear_ordenes;
GRANT EXECUTE ON PROCEDURE sp__CrearOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__CrearOrden TO role_ventas;


-- Procedimiento para buscar una orden y obtener el precio total y los productos que la componen
-- Devuelve el estado de la búsqueda donde:
-- -- 0: Búsqueda correcta
-- -- -1: No existe orden con tal ID
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__buscar_orden
PROCEDURE sp__BuscarOrden (
    IN _id_orden UUID,
    OUT _busqueda TINYINT 
)
BEGIN 
    DECLARE _existe_orden TINYINT;

    SELECT COUNT(id_orden) INTO _existe_orden
    FROM Ordenes
    WHERE id_orden = _id_orden;

    IF _existe_orden=1 THEN
        SET _busqueda = 0;

        SELECT total AS total_orden
        FROM Ordenes
        WHERE id_orden = _id_orden;

        SELECT 
            p.nombre AS nombre_producto,
            o_p.cantidad_unidades AS unidades_producto,
            o_p.subtotal AS subtotal_product
        FROM OrdenesProductos AS o_p
            LEFT JOIN Productos AS p USING (id_producto)
        WHERE o_p.id_orden = _id_orden;
    ELSE
        SET _busqueda = -1;
    END IF;
END // 
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__BuscarOrden TO role_sp__buscar_orden;
GRANT EXECUTE ON PROCEDURE sp__BuscarOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__BuscarOrden TO role_ventas;


-- Procedimiento para eliminar una orden dada su ID
-- Devuelve el estado de la eliminación donde:
-- -- 0: Eliminación correcta
-- -- -1: No existe orden con tal ID
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_st__eliminar_orden
PROCEDURE st__EliminarOrden(
    IN _id_orden UUID,
    OUT _eliminacion TINYINT 
)
BEGIN
    DECLARE _existe_orden TINYINT;

    SELECT COUNT(id_orden) INTO _existe_orden
    FROM Ordenes
    WHERE id_orden = _id_orden;

    IF _existe_orden=1 THEN
        START TRANSACTION;
        DELETE FROM Ordenes
        WHERE id_orden = _id_orden;
        SET _eliminacion = 0;
        COMMIT;
    ELSE
        SET _eliminacion = -1;
    END IF;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE st__EliminarOrden TO role_st__eliminar_orden;
GRANT EXECUTE ON PROCEDURE st__EliminarOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE st__EliminarOrden TO role_ventas;


-- Procedimiento para actualizar el estado de los productos en una orden
-- Devuelve el estado de la actualización realizada donde: 
-- -- 0: Actualización correctamente
-- -- -1: ID de orden o producto no existentes. Actualización incorrecta. Productos insuficientes y se muestran cuántos
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__actualizar_productos_orden
PROCEDURE sp__ActualizarProductosEnOrden(
    IN _id_orden UUID,
    IN _id_producto INT, 
    IN _nuevo_estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA'),
    OUT _actualizacion TINYINT
) 
BEGIN
    DECLARE _estado_actual VARCHAR(16);
    DECLARE _unidades_disponibles INT;
    DECLARE _unidades_orden INT;

    SELECT estado INTO _estado_actual
    FROM OrdenesProductos 
    WHERE id_orden = _id_orden AND id_producto = _id_producto;

    IF _estado_actual IS NULL THEN 
        SET _actualizacion = -1;

    START TRANSACTION;
    ELSEIF _estado_actual = 'PENDIENTE' AND _nuevo_estado = 'PROCESANDO' THEN
        UPDATE OrdenesProductos
        SET estado = _nuevo_estado
        WHERE id_orden = _id_orden AND id_producto = _id_producto;

        SET _actualizacion = 0;

    ELSEIF _estado_actual = 'PROCESANDO' AND _nuevo_estado = 'COMPLETADA' THEN
        SELECT cantidad_unidades INTO _unidades_orden
        FROM OrdenesProductos 
        WHERE id_orden = _id_orden AND id_producto = _id_producto;

        SELECT cantidad INTO _unidades_disponibles
        FROM Productos
        WHERE id_producto = _id_producto;

        IF _unidades_orden <= _unidades_disponibles THEN
            UPDATE OrdenesProductos
            SET estado = _nuevo_estado
            WHERE id_orden = _id_orden AND id_producto = _id_producto;

            UPDATE OrdenesProductos
            SET fecha_completada = CURDATE()
            WHERE id_orden = _id_orden AND id_producto = _id_producto;

            UPDATE Productos
            SET cantidad = cantidad-_unidades_orden
            WHERE id_producto = _id_producto;
            
            SET _actualizacion = 0;
        ELSE 
            SELECT _unidades_orden-_unidades_disponibles AS unidades_faltantes;
            SET _actualizacion = -1;
        END IF;
    ELSE
        SET _actualizacion = -1;
    END IF;
    COMMIT;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO role_sp__actualizar_productos_orden;
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO role_ventas;
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO role_produccion;


-- Procedimiento para producir (añadir) más cantidad de un cierto producto
-- Devuelve el estado de la actualización realizada donde: 
-- -- 0: Se realizó la actualización correctamente. No materias primas faltantes 
-- -- -1: Por al menos una de las materias primas para producir la cantidad solicitada es insuficiente o una de las máquinas involucradas está en falla o mantenimiento
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__producir_producto
PROCEDURE sp__ProducirProducto(
    IN _id_producto INT, 
    IN _cantidad_producir INT,
    OUT _produccion TINYINT
)
BEGIN 
    DECLARE _materias_insuficientes INT;
    DECLARE _es_producible INT;

    SET _materias_insuficientes = 0;
    SET _es_producible = 0;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_MateriasPrimasDisReq (
        nombre_materia VARCHAR(256),
        id_materia_prima INT,
        materia_prima_disponibles INT,
        materia_prima_requerida INT
    );

    INSERT INTO temp_MateriasPrimasDisReq (nombre_materia, id_materia_prima, materia_prima_disponibles, materia_prima_requerida)
    SELECT 
        m_p.nombre AS nombre_materia,
        m_p.id_materia_prima AS id_materia_prima, 
        m_p.cantidad AS materia_prima_disponibles,  
        r.cantidad*_cantidad_producir AS materia_prima_requerida
    FROM Requerimientos AS r
        INNER JOIN MateriasPrimas AS m_p USING(id_materia_prima)
    WHERE r.id_producto = _id_producto;

    SELECT COUNT(*) INTO _materias_insuficientes FROM temp_MateriasPrimasDisReq WHERE materia_prima_disponibles < materia_prima_requerida;
    SELECT COUNT(*) INTO _es_producible FROM view__productos_sin_ensamblaje_posible WHERE id_producto = _id_producto;

    IF (0 < _materias_insuficientes) OR (0 < _es_producible) THEN
        SELECT * FROM temp_MateriasPrimasDisReq WHERE materia_prima_disponibles < materia_prima_requerida;
        SELECT id_estacion_trabajo, condicion_funcionamiento FROM view__productos_sin_ensamblaje_posible WHERE id_producto = _id_producto;
        SET _produccion = -1;
    ELSE 
        START TRANSACTION;
        FOR _materia_prima IN (SELECT id_materia_prima, materia_prima_requerida FROM temp_MateriasPrimasDisReq)
        DO 
            UPDATE MateriasPrimas
            SET cantidad = cantidad-_materia_prima.materia_prima_requerida
            WHERE id_materia_prima = _materia_prima.id_materia_prima;
        END FOR;

        UPDATE Productos
        SET cantidad = cantidad+_cantidad_producir
        WHERE id_producto = _id_producto;

        SET _produccion = 0;
        COMMIT;
    END IF; 

    DROP TEMPORARY TABLE IF EXISTS temp_MateriasPrimasDisReq;
END // 
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__ProducirProducto TO role_sp__producir_producto;
GRANT EXECUTE ON PROCEDURE sp__ProducirProducto TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__ProducirProducto TO role_produccion;


-- Procedimiento para ordenar (añadir) más cantidad de una cierta materia prima
-- Devuelve el estado de la actualización realizada donde: 
-- -- 0: Se añadió (ordenó) correctamente más materia prima de la solicitada
-- -- -1: El ID de la materia prima no existe o es inválido
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__ordenar_materias_primas
PROCEDURE sp__OrdenarMateriasPrimas(
    IN _id_materia_prima INT,
    IN _cantidad_ordenar INT,
    OUT _actualizacion TINYINT
)
BEGIN
    DECLARE _existe_materia_prima TINYINT;

    SELECT COUNT(*) INTO _existe_materia_prima
    FROM MateriasPrimas
    WHERE id_materia_prima = _id_materia_prima;

    IF 0 < _existe_materia_prima THEN 
        START TRANSACTION;
        UPDATE MateriasPrimas
        SET cantidad = cantidad+_cantidad_ordenar
        WHERE id_materia_prima = _id_materia_prima;

        SET _actualizacion = 0;
        COMMIT;
    ELSE
        SET _actualizacion = -1;
    END IF;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO role_sp__ordenar_materias_primas;
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO role_almacen;
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO role_produccion;


-- Procedimiento para actualizar la condición de funcionamiento de una estación de trabajo
-- Devuelve el estado de la actualización donde:
-- -- 0: Se realizó correctamente la actualización de la condición (transición a una condición valida)
-- -- -1: La ID de la estación de trabajo no existe o es invalida. Actualización de condición inválida
DELIMITER //
CREATE OR REPLACE 
    DEFINER = role_sp__actualizar_condicion_estacion_trabajo
PROCEDURE sp__ActualizarCondicionEstacionTrabajo(
    IN _id_estacion_trabajo INT,
    IN _nueva_condicion ENUM('EXCELENTE', 'NORMAL', 'FALLA', 'MANTENIMIENTO'),
    OUT _actualizacion TINYINT
)
BEGIN
    DECLARE _condicion_actual VARCHAR(16);

    SELECT condicion_funcionamiento INTO _condicion_actual
    FROM EstacionesTrabajo
    WHERE id_estacion_trabajo = _id_estacion_trabajo;

    START TRANSACTION;
    IF _condicion_actual IS NULL THEN
        SET _actualizacion = -1;
    
    ELSEIF _condicion_actual = 'EXCELENTE' AND _nueva_condicion = 'NORMAL' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;
        SET _actualizacion = 0;
    
    ELSEIF _condicion_actual = 'NORMAL' AND _nueva_condicion = 'FALLA' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;
        SET _actualizacion = 0;
    
    ELSEIF _condicion_actual = 'FALLA' AND _nueva_condicion = 'MANTENIMIENTO' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;
        SET _actualizacion = 0;
    
    ELSEIF _condicion_actual = 'MANTENIMIENTO' AND _nueva_condicion = 'EXCELENTE' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;

        UPDATE EstacionesTrabajo
        SET ultimo_mantenimiento = CURDATE()
        WHERE id_estacion_trabajo = _id_estacion_trabajo;

        SET _actualizacion = 0;

    ELSE
        SET _actualizacion = -1;
    END IF;
    COMMIT;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__ActualizarCondicionEstacionTrabajo TO role_sp__actualizar_condicion_estacion_trabajo;
GRANT EXECUTE ON PROCEDURE sp__ActualizarCondicionEstacionTrabajo TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__ActualizarCondicionEstacionTrabajo TO role_mantenimiento;


--------------------
-- ETAPA 08: Población de tablas de `Ordenes` y `OrdenesProductos`.
--  Poblado de las tablas empleando el procedimiento almacenado `CrearOrden`
--  Los datos fueron escogidos de forma aleatoria usando `mimesis` y los datos previamente generados
--  El proceso completo en código se encuentra en la carpeta `./data` del proyecto
--------------------

CALL sp__CrearOrden('Pueblo Mercado', '2026-11-26', '[{"id_producto": 100754, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 16}, {"id_producto": 726072, "cantidad_unidades": 16}, {"id_producto": 922695, "cantidad_unidades": 10}, {"id_producto": 533991, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Garbina Abeyta', '2026-08-24', '[{"id_producto": 739969, "cantidad_unidades": 3}, {"id_producto": 922695, "cantidad_unidades": 15}, {"id_producto": 162962, "cantidad_unidades": 17}, {"id_producto": 531563, "cantidad_unidades": 6}, {"id_producto": 828965, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Allyce Gracia', '2026-08-04', '[{"id_producto": 184100, "cantidad_unidades": 17}, {"id_producto": 533991, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 14}, {"id_producto": 616123, "cantidad_unidades": 17}, {"id_producto": 610090, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Ruben Rascón', '2026-04-24', '[{"id_producto": 149345, "cantidad_unidades": 3}, {"id_producto": 181850, "cantidad_unidades": 13}, {"id_producto": 100754, "cantidad_unidades": 10}, {"id_producto": 535407, "cantidad_unidades": 8}, {"id_producto": 603739, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Dina Kanzaki', '2026-07-29', '[{"id_producto": 808211, "cantidad_unidades": 19}, {"id_producto": 922695, "cantidad_unidades": 19}, {"id_producto": 583731, "cantidad_unidades": 8}, {"id_producto": 697399, "cantidad_unidades": 6}, {"id_producto": 609074, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Severo Botello', '2026-05-26', '[{"id_producto": 181850, "cantidad_unidades": 6}, {"id_producto": 743103, "cantidad_unidades": 19}, {"id_producto": 569432, "cantidad_unidades": 13}, {"id_producto": 733497, "cantidad_unidades": 16}, {"id_producto": 227623, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Mannie Limón', '2026-02-20', '[{"id_producto": 722727, "cantidad_unidades": 11}, {"id_producto": 120276, "cantidad_unidades": 13}, {"id_producto": 603739, "cantidad_unidades": 9}, {"id_producto": 179398, "cantidad_unidades": 3}, {"id_producto": 967015, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Carmita Ureña', '2026-08-11', '[{"id_producto": 617885, "cantidad_unidades": 18}, {"id_producto": 916827, "cantidad_unidades": 13}, {"id_producto": 743103, "cantidad_unidades": 8}, {"id_producto": 886036, "cantidad_unidades": 18}, {"id_producto": 174536, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Elvira Montaño', '2026-06-29', '[{"id_producto": 616123, "cantidad_unidades": 19}, {"id_producto": 174536, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 9}, {"id_producto": 617885, "cantidad_unidades": 3}, {"id_producto": 743103, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Benigna Sánchez', '2026-10-13', '[{"id_producto": 328507, "cantidad_unidades": 13}, {"id_producto": 497296, "cantidad_unidades": 17}, {"id_producto": 531563, "cantidad_unidades": 16}, {"id_producto": 313886, "cantidad_unidades": 5}, {"id_producto": 120276, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Bibiana Echevarría', '2026-05-19', '[{"id_producto": 340702, "cantidad_unidades": 5}, {"id_producto": 241384, "cantidad_unidades": 10}, {"id_producto": 697399, "cantidad_unidades": 15}, {"id_producto": 181850, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Amalure Robles', '2026-05-22', '[{"id_producto": 739969, "cantidad_unidades": 16}, {"id_producto": 340702, "cantidad_unidades": 6}, {"id_producto": 497296, "cantidad_unidades": 10}, {"id_producto": 162962, "cantidad_unidades": 12}, {"id_producto": 743103, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Dolce Muñoz', '2026-11-14', '[{"id_producto": 179398, "cantidad_unidades": 16}, {"id_producto": 561036, "cantidad_unidades": 13}, {"id_producto": 184100, "cantidad_unidades": 3}, {"id_producto": 535407, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Julian Ocampo', '2026-09-13', '[{"id_producto": 603739, "cantidad_unidades": 15}, {"id_producto": 181850, "cantidad_unidades": 10}, {"id_producto": 924564, "cantidad_unidades": 19}, {"id_producto": 617885, "cantidad_unidades": 2}, {"id_producto": 241384, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Rufo Esquivel', '2026-11-07', '[{"id_producto": 924564, "cantidad_unidades": 5}, {"id_producto": 174536, "cantidad_unidades": 12}, {"id_producto": 313886, "cantidad_unidades": 10}, {"id_producto": 777155, "cantidad_unidades": 6}, {"id_producto": 603739, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Engracia Paz', '2026-07-03', '[{"id_producto": 931434, "cantidad_unidades": 8}, {"id_producto": 967015, "cantidad_unidades": 11}, {"id_producto": 300610, "cantidad_unidades": 16}, {"id_producto": 722727, "cantidad_unidades": 17}, {"id_producto": 916827, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Quique Barraza', '2026-10-21', '[{"id_producto": 777155, "cantidad_unidades": 13}, {"id_producto": 569432, "cantidad_unidades": 16}, {"id_producto": 174536, "cantidad_unidades": 6}, {"id_producto": 100754, "cantidad_unidades": 17}, {"id_producto": 181850, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Juan Quinta', '2026-10-31', '[{"id_producto": 149345, "cantidad_unidades": 9}, {"id_producto": 184778, "cantidad_unidades": 2}, {"id_producto": 561036, "cantidad_unidades": 9}, {"id_producto": 610090, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Estevon Raya', '2026-01-21', '[{"id_producto": 181850, "cantidad_unidades": 9}, {"id_producto": 533991, "cantidad_unidades": 10}, {"id_producto": 179398, "cantidad_unidades": 16}, {"id_producto": 561036, "cantidad_unidades": 3}, {"id_producto": 174536, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Eneas Carrero', '2026-02-14', '[{"id_producto": 278407, "cantidad_unidades": 19}, {"id_producto": 722070, "cantidad_unidades": 8}, {"id_producto": 120276, "cantidad_unidades": 3}, {"id_producto": 313886, "cantidad_unidades": 9}, {"id_producto": 650727, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Victoro Ponce', '2026-01-08', '[{"id_producto": 569432, "cantidad_unidades": 10}, {"id_producto": 922695, "cantidad_unidades": 17}, {"id_producto": 149345, "cantidad_unidades": 12}, {"id_producto": 227623, "cantidad_unidades": 7}, {"id_producto": 722070, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Belle Vélez', '2026-10-20', '[{"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 609074, "cantidad_unidades": 3}, {"id_producto": 192178, "cantidad_unidades": 4}, {"id_producto": 185673, "cantidad_unidades": 16}, {"id_producto": 179398, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Hermosa Tórrez', '2026-04-23', '[{"id_producto": 227623, "cantidad_unidades": 16}, {"id_producto": 181850, "cantidad_unidades": 2}, {"id_producto": 650727, "cantidad_unidades": 6}, {"id_producto": 340702, "cantidad_unidades": 16}, {"id_producto": 497296, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Teo Valentín', '2026-09-07', '[{"id_producto": 931434, "cantidad_unidades": 13}, {"id_producto": 722727, "cantidad_unidades": 17}, {"id_producto": 561036, "cantidad_unidades": 5}, {"id_producto": 739969, "cantidad_unidades": 15}, {"id_producto": 120276, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Xalvador Kanzaki', '2026-10-25', '[{"id_producto": 328507, "cantidad_unidades": 18}, {"id_producto": 616123, "cantidad_unidades": 13}, {"id_producto": 583731, "cantidad_unidades": 15}, {"id_producto": 571913, "cantidad_unidades": 10}, {"id_producto": 535407, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Aldonza Rivas', '2026-05-21', '[{"id_producto": 616123, "cantidad_unidades": 5}, {"id_producto": 967015, "cantidad_unidades": 14}, {"id_producto": 497296, "cantidad_unidades": 18}, {"id_producto": 100754, "cantidad_unidades": 19}, {"id_producto": 583731, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Damario Tamez', '2026-10-17', '[{"id_producto": 328507, "cantidad_unidades": 18}, {"id_producto": 120276, "cantidad_unidades": 17}, {"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 931434, "cantidad_unidades": 7}, {"id_producto": 497296, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Roldan Toledo', '2026-10-22', '[{"id_producto": 149345, "cantidad_unidades": 14}, {"id_producto": 739969, "cantidad_unidades": 10}, {"id_producto": 328507, "cantidad_unidades": 8}, {"id_producto": 697399, "cantidad_unidades": 7}, {"id_producto": 179398, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Estephanie Ibarra', '2026-05-30', '[{"id_producto": 162962, "cantidad_unidades": 11}, {"id_producto": 300610, "cantidad_unidades": 2}, {"id_producto": 328507, "cantidad_unidades": 3}, {"id_producto": 662099, "cantidad_unidades": 8}, {"id_producto": 569432, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Mano Macías', '2026-01-17', '[{"id_producto": 616123, "cantidad_unidades": 2}, {"id_producto": 610090, "cantidad_unidades": 16}, {"id_producto": 227623, "cantidad_unidades": 13}, {"id_producto": 922695, "cantidad_unidades": 7}, {"id_producto": 497296, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Dreena Puga', '2026-03-30', '[{"id_producto": 886036, "cantidad_unidades": 6}, {"id_producto": 609074, "cantidad_unidades": 15}, {"id_producto": 733497, "cantidad_unidades": 17}, {"id_producto": 328507, "cantidad_unidades": 17}, {"id_producto": 617885, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Teyo Hernández', '2026-11-09', '[{"id_producto": 497296, "cantidad_unidades": 3}, {"id_producto": 340702, "cantidad_unidades": 2}, {"id_producto": 227623, "cantidad_unidades": 18}, {"id_producto": 313886, "cantidad_unidades": 7}, {"id_producto": 531563, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Abund Tamayo', '2026-08-11', '[{"id_producto": 571913, "cantidad_unidades": 6}, {"id_producto": 650727, "cantidad_unidades": 5}, {"id_producto": 513560, "cantidad_unidades": 17}, {"id_producto": 916827, "cantidad_unidades": 10}, {"id_producto": 535407, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Clementina Lemus', '2026-09-16', '[{"id_producto": 922695, "cantidad_unidades": 4}, {"id_producto": 886036, "cantidad_unidades": 6}, {"id_producto": 571913, "cantidad_unidades": 7}, {"id_producto": 617885, "cantidad_unidades": 12}, {"id_producto": 967015, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Silverio Navarrete', '2026-10-29', '[{"id_producto": 743103, "cantidad_unidades": 6}, {"id_producto": 722070, "cantidad_unidades": 6}, {"id_producto": 535407, "cantidad_unidades": 6}, {"id_producto": 192178, "cantidad_unidades": 2}, {"id_producto": 533991, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Cesaro Leyva', '2026-05-02', '[{"id_producto": 313886, "cantidad_unidades": 8}, {"id_producto": 513560, "cantidad_unidades": 2}, {"id_producto": 610090, "cantidad_unidades": 9}, {"id_producto": 967015, "cantidad_unidades": 4}, {"id_producto": 733497, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Eli Quiñones', '2026-10-14', '[{"id_producto": 340702, "cantidad_unidades": 6}, {"id_producto": 241384, "cantidad_unidades": 16}, {"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 726072, "cantidad_unidades": 16}, {"id_producto": 610090, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Ramirez Adame', '2026-06-02', '[{"id_producto": 184100, "cantidad_unidades": 16}, {"id_producto": 916827, "cantidad_unidades": 4}, {"id_producto": 185673, "cantidad_unidades": 6}, {"id_producto": 535407, "cantidad_unidades": 13}, {"id_producto": 278407, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Celesta Pérez', '2026-11-03', '[{"id_producto": 184778, "cantidad_unidades": 13}, {"id_producto": 497296, "cantidad_unidades": 4}, {"id_producto": 726072, "cantidad_unidades": 19}, {"id_producto": 739969, "cantidad_unidades": 19}, {"id_producto": 241384, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Tauro Paredes', '2026-06-29', '[{"id_producto": 616123, "cantidad_unidades": 2}, {"id_producto": 571913, "cantidad_unidades": 17}, {"id_producto": 777155, "cantidad_unidades": 18}, {"id_producto": 916827, "cantidad_unidades": 17}, {"id_producto": 278407, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Dalila Sisneros', '2026-10-16', '[{"id_producto": 609074, "cantidad_unidades": 15}, {"id_producto": 603739, "cantidad_unidades": 15}, {"id_producto": 184778, "cantidad_unidades": 19}, {"id_producto": 227623, "cantidad_unidades": 18}, {"id_producto": 931434, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Bryssa Jimínez', '2026-11-01', '[{"id_producto": 609074, "cantidad_unidades": 10}, {"id_producto": 227623, "cantidad_unidades": 13}, {"id_producto": 617885, "cantidad_unidades": 4}, {"id_producto": 571913, "cantidad_unidades": 16}, {"id_producto": 924564, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Alegria Centeno', '2026-06-16', '[{"id_producto": 743103, "cantidad_unidades": 4}, {"id_producto": 184778, "cantidad_unidades": 11}, {"id_producto": 149345, "cantidad_unidades": 4}, {"id_producto": 808211, "cantidad_unidades": 19}, {"id_producto": 533991, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Hernandez Montemayor', '2026-08-14', '[{"id_producto": 617885, "cantidad_unidades": 12}, {"id_producto": 497296, "cantidad_unidades": 11}, {"id_producto": 184778, "cantidad_unidades": 11}, {"id_producto": 278407, "cantidad_unidades": 11}, {"id_producto": 610090, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Coleta Escamilla', '2026-09-19', '[{"id_producto": 192178, "cantidad_unidades": 18}, {"id_producto": 916827, "cantidad_unidades": 10}, {"id_producto": 531563, "cantidad_unidades": 5}, {"id_producto": 886036, "cantidad_unidades": 3}, {"id_producto": 184100, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Criston Holguín', '2026-05-09', '[{"id_producto": 916827, "cantidad_unidades": 3}, {"id_producto": 513560, "cantidad_unidades": 19}, {"id_producto": 828965, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 9}, {"id_producto": 241384, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Chrisanne Banda', '2026-02-05', '[{"id_producto": 697399, "cantidad_unidades": 19}, {"id_producto": 886036, "cantidad_unidades": 2}, {"id_producto": 227623, "cantidad_unidades": 3}, {"id_producto": 617885, "cantidad_unidades": 10}, {"id_producto": 610090, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Armanda Arce', '2026-06-26', '[{"id_producto": 185673, "cantidad_unidades": 16}, {"id_producto": 662099, "cantidad_unidades": 11}, {"id_producto": 162962, "cantidad_unidades": 6}, {"id_producto": 184778, "cantidad_unidades": 13}, {"id_producto": 828965, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Pirro Rael', '2026-06-14', '[{"id_producto": 184100, "cantidad_unidades": 3}, {"id_producto": 739969, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 13}, {"id_producto": 722727, "cantidad_unidades": 7}, {"id_producto": 278407, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Teyo Archuleta', '2026-01-05', '[{"id_producto": 184778, "cantidad_unidades": 18}, {"id_producto": 241384, "cantidad_unidades": 12}, {"id_producto": 697399, "cantidad_unidades": 2}, {"id_producto": 278407, "cantidad_unidades": 17}, {"id_producto": 743103, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Renaldo Pacheco', '2026-08-26', '[{"id_producto": 924564, "cantidad_unidades": 4}, {"id_producto": 184100, "cantidad_unidades": 18}, {"id_producto": 149345, "cantidad_unidades": 17}, {"id_producto": 313886, "cantidad_unidades": 17}, {"id_producto": 227623, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Sebastiano Krauel natera', '2026-02-21', '[{"id_producto": 743103, "cantidad_unidades": 17}, {"id_producto": 571913, "cantidad_unidades": 17}, {"id_producto": 162962, "cantidad_unidades": 15}, {"id_producto": 569432, "cantidad_unidades": 16}, {"id_producto": 924564, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Xalbador Dueñas', '2026-04-27', '[{"id_producto": 227623, "cantidad_unidades": 7}, {"id_producto": 162962, "cantidad_unidades": 9}, {"id_producto": 603739, "cantidad_unidades": 8}, {"id_producto": 300610, "cantidad_unidades": 13}, {"id_producto": 583731, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Pirro Rosario', '2026-03-26', '[{"id_producto": 100754, "cantidad_unidades": 17}, {"id_producto": 181850, "cantidad_unidades": 18}, {"id_producto": 241384, "cantidad_unidades": 12}, {"id_producto": 184778, "cantidad_unidades": 8}, {"id_producto": 533991, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Mauricio Barragán', '2026-04-22', '[{"id_producto": 916827, "cantidad_unidades": 18}, {"id_producto": 535407, "cantidad_unidades": 3}, {"id_producto": 722727, "cantidad_unidades": 8}, {"id_producto": 610090, "cantidad_unidades": 7}, {"id_producto": 278407, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Adella Nevárez', '2026-03-31', '[{"id_producto": 179398, "cantidad_unidades": 19}, {"id_producto": 726072, "cantidad_unidades": 15}, {"id_producto": 149345, "cantidad_unidades": 5}, {"id_producto": 916827, "cantidad_unidades": 6}, {"id_producto": 886036, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Gustavo Vergara', '2026-03-10', '[{"id_producto": 603739, "cantidad_unidades": 17}, {"id_producto": 924564, "cantidad_unidades": 17}, {"id_producto": 650727, "cantidad_unidades": 2}, {"id_producto": 184100, "cantidad_unidades": 17}, {"id_producto": 828965, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Ginebra Lucero', '2026-11-23', '[{"id_producto": 120276, "cantidad_unidades": 18}, {"id_producto": 313886, "cantidad_unidades": 15}, {"id_producto": 662099, "cantidad_unidades": 19}, {"id_producto": 184100, "cantidad_unidades": 10}, {"id_producto": 174536, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Anunciacion Anguiano', '2026-06-30', '[{"id_producto": 120276, "cantidad_unidades": 19}, {"id_producto": 662099, "cantidad_unidades": 6}, {"id_producto": 583731, "cantidad_unidades": 17}, {"id_producto": 100754, "cantidad_unidades": 3}, {"id_producto": 313886, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Jovian Salas', '2026-04-21', '[{"id_producto": 179398, "cantidad_unidades": 7}, {"id_producto": 922695, "cantidad_unidades": 11}, {"id_producto": 617885, "cantidad_unidades": 16}, {"id_producto": 328507, "cantidad_unidades": 4}, {"id_producto": 100754, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Romano Dávila', '2026-09-03', '[{"id_producto": 916827, "cantidad_unidades": 14}, {"id_producto": 571913, "cantidad_unidades": 16}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 808211, "cantidad_unidades": 14}, {"id_producto": 241384, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Mauro Alva', '2026-01-23', '[{"id_producto": 149345, "cantidad_unidades": 18}, {"id_producto": 616123, "cantidad_unidades": 2}, {"id_producto": 922695, "cantidad_unidades": 18}, {"id_producto": 174536, "cantidad_unidades": 18}, {"id_producto": 609074, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Camila Villegas', '2026-01-26', '[{"id_producto": 278407, "cantidad_unidades": 18}, {"id_producto": 571913, "cantidad_unidades": 9}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 184778, "cantidad_unidades": 19}, {"id_producto": 179398, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Evarado Xana', '2026-11-01', '[{"id_producto": 617885, "cantidad_unidades": 6}, {"id_producto": 610090, "cantidad_unidades": 13}, {"id_producto": 192178, "cantidad_unidades": 6}, {"id_producto": 185673, "cantidad_unidades": 19}, {"id_producto": 184100, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Placido Guajardo', '2026-10-20', '[{"id_producto": 531563, "cantidad_unidades": 5}, {"id_producto": 603739, "cantidad_unidades": 9}, {"id_producto": 726072, "cantidad_unidades": 2}, {"id_producto": 571913, "cantidad_unidades": 3}, {"id_producto": 617885, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Filipa Mateo', '2026-06-28', '[{"id_producto": 561036, "cantidad_unidades": 13}, {"id_producto": 583731, "cantidad_unidades": 16}, {"id_producto": 931434, "cantidad_unidades": 6}, {"id_producto": 603739, "cantidad_unidades": 6}, {"id_producto": 743103, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Victor Jiménez', '2026-04-29', '[{"id_producto": 583731, "cantidad_unidades": 6}, {"id_producto": 313886, "cantidad_unidades": 19}, {"id_producto": 120276, "cantidad_unidades": 19}, {"id_producto": 571913, "cantidad_unidades": 18}, {"id_producto": 967015, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Galeno Rolón', '2026-02-14', '[{"id_producto": 185673, "cantidad_unidades": 5}, {"id_producto": 278407, "cantidad_unidades": 8}, {"id_producto": 828965, "cantidad_unidades": 3}, {"id_producto": 886036, "cantidad_unidades": 5}, {"id_producto": 120276, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Abel Gastélum', '2026-09-01', '[{"id_producto": 531563, "cantidad_unidades": 7}, {"id_producto": 227623, "cantidad_unidades": 13}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 697399, "cantidad_unidades": 14}, {"id_producto": 828965, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Aurkena Heredia', '2026-05-21', '[{"id_producto": 610090, "cantidad_unidades": 14}, {"id_producto": 497296, "cantidad_unidades": 7}, {"id_producto": 616123, "cantidad_unidades": 13}, {"id_producto": 603739, "cantidad_unidades": 16}, {"id_producto": 733497, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Miguel Marrero', '2026-04-21', '[{"id_producto": 278407, "cantidad_unidades": 2}, {"id_producto": 916827, "cantidad_unidades": 16}, {"id_producto": 328507, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 15}, {"id_producto": 617885, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Everardo Zamudio', '2026-08-23', '[{"id_producto": 931434, "cantidad_unidades": 9}, {"id_producto": 561036, "cantidad_unidades": 14}, {"id_producto": 571913, "cantidad_unidades": 11}, {"id_producto": 617885, "cantidad_unidades": 17}, {"id_producto": 192178, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Fonda Otero', '2026-03-27', '[{"id_producto": 184100, "cantidad_unidades": 18}, {"id_producto": 181850, "cantidad_unidades": 5}, {"id_producto": 733497, "cantidad_unidades": 4}, {"id_producto": 916827, "cantidad_unidades": 14}, {"id_producto": 609074, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Cirilo Tórrez', '2026-04-10', '[{"id_producto": 561036, "cantidad_unidades": 4}, {"id_producto": 533991, "cantidad_unidades": 6}, {"id_producto": 609074, "cantidad_unidades": 11}, {"id_producto": 931434, "cantidad_unidades": 6}, {"id_producto": 583731, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Franco Jaimes', '2026-09-08', '[{"id_producto": 241384, "cantidad_unidades": 10}, {"id_producto": 886036, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 12}, {"id_producto": 931434, "cantidad_unidades": 4}, {"id_producto": 617885, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Palben Paredes', '2026-01-08', '[{"id_producto": 313886, "cantidad_unidades": 18}, {"id_producto": 149345, "cantidad_unidades": 9}, {"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 179398, "cantidad_unidades": 9}, {"id_producto": 916827, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Heloise Vigil', '2026-04-09', '[{"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 569432, "cantidad_unidades": 10}, {"id_producto": 184100, "cantidad_unidades": 10}, {"id_producto": 300610, "cantidad_unidades": 11}, {"id_producto": 650727, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Marcos Flores', '2026-09-23', '[{"id_producto": 184778, "cantidad_unidades": 12}, {"id_producto": 610090, "cantidad_unidades": 16}, {"id_producto": 886036, "cantidad_unidades": 10}, {"id_producto": 340702, "cantidad_unidades": 18}, {"id_producto": 739969, "cantidad_unidades": 9}]', @id_orden);
CALL sp__CrearOrden('Garbina Armijo', '2026-01-23', '[{"id_producto": 227623, "cantidad_unidades": 14}, {"id_producto": 179398, "cantidad_unidades": 18}, {"id_producto": 722070, "cantidad_unidades": 11}, {"id_producto": 149345, "cantidad_unidades": 5}, {"id_producto": 722727, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Tohias Benavides', '2026-02-08', '[{"id_producto": 535407, "cantidad_unidades": 4}, {"id_producto": 609074, "cantidad_unidades": 19}, {"id_producto": 777155, "cantidad_unidades": 14}, {"id_producto": 328507, "cantidad_unidades": 7}, {"id_producto": 179398, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Brissa Alcaraz', '2026-05-14', '[{"id_producto": 697399, "cantidad_unidades": 19}, {"id_producto": 192178, "cantidad_unidades": 11}, {"id_producto": 828965, "cantidad_unidades": 18}, {"id_producto": 733497, "cantidad_unidades": 8}, {"id_producto": 162962, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Chavelle Zarate', '2026-02-26', '[{"id_producto": 162962, "cantidad_unidades": 17}, {"id_producto": 149345, "cantidad_unidades": 14}, {"id_producto": 227623, "cantidad_unidades": 12}, {"id_producto": 610090, "cantidad_unidades": 2}, {"id_producto": 583731, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Xavier Kranz sans', '2026-05-09', '[{"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 179398, "cantidad_unidades": 14}, {"id_producto": 808211, "cantidad_unidades": 2}, {"id_producto": 583731, "cantidad_unidades": 10}, {"id_producto": 241384, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Orland Rivera', '2026-10-15', '[{"id_producto": 531563, "cantidad_unidades": 3}, {"id_producto": 149345, "cantidad_unidades": 4}, {"id_producto": 120276, "cantidad_unidades": 17}, {"id_producto": 650727, "cantidad_unidades": 8}, {"id_producto": 616123, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Teodoro Gaona', '2026-10-29', '[{"id_producto": 924564, "cantidad_unidades": 8}, {"id_producto": 617885, "cantidad_unidades": 11}, {"id_producto": 571913, "cantidad_unidades": 11}, {"id_producto": 583731, "cantidad_unidades": 19}, {"id_producto": 184778, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Nicanor Fajardo', '2026-09-07', '[{"id_producto": 531563, "cantidad_unidades": 12}, {"id_producto": 616123, "cantidad_unidades": 5}, {"id_producto": 743103, "cantidad_unidades": 4}, {"id_producto": 722070, "cantidad_unidades": 8}, {"id_producto": 650727, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Alfreda Flórez', '2026-11-03', '[{"id_producto": 241384, "cantidad_unidades": 11}, {"id_producto": 603739, "cantidad_unidades": 6}, {"id_producto": 184100, "cantidad_unidades": 8}, {"id_producto": 922695, "cantidad_unidades": 14}, {"id_producto": 300610, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Dina Escamilla', '2026-05-26', '[{"id_producto": 617885, "cantidad_unidades": 17}, {"id_producto": 497296, "cantidad_unidades": 7}, {"id_producto": 313886, "cantidad_unidades": 6}, {"id_producto": 179398, "cantidad_unidades": 3}, {"id_producto": 328507, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Alfredo Véliz', '2026-08-12', '[{"id_producto": 278407, "cantidad_unidades": 7}, {"id_producto": 916827, "cantidad_unidades": 13}, {"id_producto": 162962, "cantidad_unidades": 16}, {"id_producto": 184778, "cantidad_unidades": 2}, {"id_producto": 967015, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Toli Ayala', '2026-05-20', '[{"id_producto": 739969, "cantidad_unidades": 8}, {"id_producto": 916827, "cantidad_unidades": 5}, {"id_producto": 328507, "cantidad_unidades": 13}, {"id_producto": 184100, "cantidad_unidades": 15}, {"id_producto": 227623, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Rico Zayas', '2026-10-17', '[{"id_producto": 313886, "cantidad_unidades": 17}, {"id_producto": 227623, "cantidad_unidades": 6}, {"id_producto": 569432, "cantidad_unidades": 2}, {"id_producto": 828965, "cantidad_unidades": 15}, {"id_producto": 650727, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Adoracion Araña', '2026-10-07', '[{"id_producto": 617885, "cantidad_unidades": 4}, {"id_producto": 733497, "cantidad_unidades": 19}, {"id_producto": 497296, "cantidad_unidades": 11}, {"id_producto": 185673, "cantidad_unidades": 17}, {"id_producto": 149345, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Miguel Quezada', '2026-09-19', '[{"id_producto": 569432, "cantidad_unidades": 3}, {"id_producto": 181850, "cantidad_unidades": 11}, {"id_producto": 743103, "cantidad_unidades": 2}, {"id_producto": 184778, "cantidad_unidades": 8}, {"id_producto": 583731, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Galtero Krauel natera', '2026-02-07', '[{"id_producto": 726072, "cantidad_unidades": 14}, {"id_producto": 583731, "cantidad_unidades": 14}, {"id_producto": 603739, "cantidad_unidades": 15}, {"id_producto": 609074, "cantidad_unidades": 16}, {"id_producto": 610090, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Salbatore Verdugo', '2026-08-07', '[{"id_producto": 181850, "cantidad_unidades": 15}, {"id_producto": 916827, "cantidad_unidades": 4}, {"id_producto": 120276, "cantidad_unidades": 3}, {"id_producto": 650727, "cantidad_unidades": 15}, {"id_producto": 886036, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Alameda Esparza', '2026-02-21', '[{"id_producto": 241384, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 9}, {"id_producto": 924564, "cantidad_unidades": 7}, {"id_producto": 650727, "cantidad_unidades": 8}, {"id_producto": 571913, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Victorino Lomeli', '2026-01-05', '[{"id_producto": 192178, "cantidad_unidades": 18}, {"id_producto": 610090, "cantidad_unidades": 10}, {"id_producto": 340702, "cantidad_unidades": 19}, {"id_producto": 569432, "cantidad_unidades": 3}, {"id_producto": 662099, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Carlita Estrada', '2026-08-17', '[{"id_producto": 184778, "cantidad_unidades": 19}, {"id_producto": 571913, "cantidad_unidades": 6}, {"id_producto": 922695, "cantidad_unidades": 5}, {"id_producto": 583731, "cantidad_unidades": 5}, {"id_producto": 241384, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Eleanora Suárez', '2026-01-02', '[{"id_producto": 610090, "cantidad_unidades": 13}, {"id_producto": 535407, "cantidad_unidades": 9}, {"id_producto": 916827, "cantidad_unidades": 15}, {"id_producto": 184100, "cantidad_unidades": 2}, {"id_producto": 603739, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Reyes Rosas', '2026-09-16', '[{"id_producto": 533991, "cantidad_unidades": 17}, {"id_producto": 616123, "cantidad_unidades": 6}, {"id_producto": 583731, "cantidad_unidades": 19}, {"id_producto": 726072, "cantidad_unidades": 4}, {"id_producto": 179398, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Felippe Castellanos', '2026-05-27', '[{"id_producto": 300610, "cantidad_unidades": 7}, {"id_producto": 313886, "cantidad_unidades": 7}, {"id_producto": 241384, "cantidad_unidades": 7}, {"id_producto": 662099, "cantidad_unidades": 5}, {"id_producto": 924564, "cantidad_unidades": 16}]', @id_orden);
CALL sp__CrearOrden('Victorio Yáñez', '2026-09-08', '[{"id_producto": 227623, "cantidad_unidades": 16}, {"id_producto": 497296, "cantidad_unidades": 7}, {"id_producto": 149345, "cantidad_unidades": 8}, {"id_producto": 617885, "cantidad_unidades": 6}, {"id_producto": 533991, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Platon Jaramillo', '2026-01-07', '[{"id_producto": 722070, "cantidad_unidades": 2}, {"id_producto": 328507, "cantidad_unidades": 8}, {"id_producto": 241384, "cantidad_unidades": 7}, {"id_producto": 722727, "cantidad_unidades": 9}, {"id_producto": 278407, "cantidad_unidades": 12}]', @id_orden);
CALL sp__CrearOrden('Iliana Guajardo', '2026-06-25', '[{"id_producto": 808211, "cantidad_unidades": 12}, {"id_producto": 886036, "cantidad_unidades": 17}, {"id_producto": 828965, "cantidad_unidades": 10}, {"id_producto": 922695, "cantidad_unidades": 4}, {"id_producto": 184778, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Alfonsa Nava', '2026-06-07', '[{"id_producto": 184100, "cantidad_unidades": 11}, {"id_producto": 497296, "cantidad_unidades": 3}, {"id_producto": 603739, "cantidad_unidades": 9}, {"id_producto": 181850, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Agnes Villaseñor', '2026-10-19', '[{"id_producto": 571913, "cantidad_unidades": 6}, {"id_producto": 739969, "cantidad_unidades": 10}, {"id_producto": 569432, "cantidad_unidades": 3}, {"id_producto": 662099, "cantidad_unidades": 4}, {"id_producto": 924564, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Damita Pagan', '2026-11-28', '[{"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 886036, "cantidad_unidades": 7}, {"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 149345, "cantidad_unidades": 14}, {"id_producto": 328507, "cantidad_unidades": 9}]', @id_orden);
CALL sp__CrearOrden('Nemesio Yanes', '2026-04-05', '[{"id_producto": 967015, "cantidad_unidades": 17}, {"id_producto": 886036, "cantidad_unidades": 14}, {"id_producto": 184778, "cantidad_unidades": 15}, {"id_producto": 733497, "cantidad_unidades": 15}, {"id_producto": 569432, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Patrido Rentería', '2026-11-26', '[{"id_producto": 726072, "cantidad_unidades": 16}, {"id_producto": 192178, "cantidad_unidades": 16}, {"id_producto": 924564, "cantidad_unidades": 17}, {"id_producto": 179398, "cantidad_unidades": 17}, {"id_producto": 617885, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Beinvenido Elizondo', '2026-11-24', '[{"id_producto": 179398, "cantidad_unidades": 14}, {"id_producto": 100754, "cantidad_unidades": 17}, {"id_producto": 184778, "cantidad_unidades": 18}, {"id_producto": 120276, "cantidad_unidades": 13}, {"id_producto": 777155, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Turi Leal', '2026-01-12', '[{"id_producto": 922695, "cantidad_unidades": 19}, {"id_producto": 583731, "cantidad_unidades": 12}, {"id_producto": 697399, "cantidad_unidades": 15}, {"id_producto": 328507, "cantidad_unidades": 7}, {"id_producto": 722727, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Timoteo Valenzuela', '2026-05-03', '[{"id_producto": 650727, "cantidad_unidades": 13}, {"id_producto": 192178, "cantidad_unidades": 11}, {"id_producto": 722070, "cantidad_unidades": 12}, {"id_producto": 662099, "cantidad_unidades": 19}, {"id_producto": 179398, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Cipriana Gamez', '2026-10-13', '[{"id_producto": 617885, "cantidad_unidades": 17}, {"id_producto": 733497, "cantidad_unidades": 12}, {"id_producto": 241384, "cantidad_unidades": 6}, {"id_producto": 886036, "cantidad_unidades": 4}, {"id_producto": 181850, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Aldona Madrid', '2026-11-26', '[{"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 967015, "cantidad_unidades": 13}, {"id_producto": 192178, "cantidad_unidades": 7}, {"id_producto": 149345, "cantidad_unidades": 18}, {"id_producto": 185673, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Felisa Castro', '2026-08-15', '[{"id_producto": 181850, "cantidad_unidades": 19}, {"id_producto": 184778, "cantidad_unidades": 11}, {"id_producto": 561036, "cantidad_unidades": 3}, {"id_producto": 149345, "cantidad_unidades": 19}, {"id_producto": 609074, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Ginebra Espinosa', '2026-09-21', '[{"id_producto": 278407, "cantidad_unidades": 3}, {"id_producto": 777155, "cantidad_unidades": 19}, {"id_producto": 149345, "cantidad_unidades": 8}, {"id_producto": 967015, "cantidad_unidades": 2}, {"id_producto": 733497, "cantidad_unidades": 8}]', @id_orden);
CALL sp__CrearOrden('Raimundo Griego', '2026-10-16', '[{"id_producto": 181850, "cantidad_unidades": 19}, {"id_producto": 278407, "cantidad_unidades": 18}, {"id_producto": 120276, "cantidad_unidades": 18}, {"id_producto": 739969, "cantidad_unidades": 14}, {"id_producto": 513560, "cantidad_unidades": 19}]', @id_orden);
CALL sp__CrearOrden('Esme Godoy', '2026-01-07', '[{"id_producto": 722070, "cantidad_unidades": 9}, {"id_producto": 922695, "cantidad_unidades": 16}, {"id_producto": 533991, "cantidad_unidades": 11}, {"id_producto": 650727, "cantidad_unidades": 6}, {"id_producto": 278407, "cantidad_unidades": 7}]', @id_orden);
CALL sp__CrearOrden('Lazaro Saldivar', '2026-05-28', '[{"id_producto": 278407, "cantidad_unidades": 2}, {"id_producto": 777155, "cantidad_unidades": 6}, {"id_producto": 733497, "cantidad_unidades": 10}, {"id_producto": 571913, "cantidad_unidades": 9}, {"id_producto": 497296, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Alyss Yami', '2026-10-13', '[{"id_producto": 617885, "cantidad_unidades": 8}, {"id_producto": 886036, "cantidad_unidades": 11}, {"id_producto": 610090, "cantidad_unidades": 7}, {"id_producto": 603739, "cantidad_unidades": 13}, {"id_producto": 609074, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Frasco Puga', '2026-04-21', '[{"id_producto": 616123, "cantidad_unidades": 11}, {"id_producto": 162962, "cantidad_unidades": 2}, {"id_producto": 650727, "cantidad_unidades": 19}, {"id_producto": 697399, "cantidad_unidades": 5}, {"id_producto": 561036, "cantidad_unidades": 6}]', @id_orden);
CALL sp__CrearOrden('Ramone Haro', '2026-01-24', '[{"id_producto": 184778, "cantidad_unidades": 14}, {"id_producto": 185673, "cantidad_unidades": 13}, {"id_producto": 697399, "cantidad_unidades": 7}, {"id_producto": 313886, "cantidad_unidades": 3}, {"id_producto": 616123, "cantidad_unidades": 2}]', @id_orden);
CALL sp__CrearOrden('Danita Olmos', '2026-06-30', '[{"id_producto": 569432, "cantidad_unidades": 8}, {"id_producto": 617885, "cantidad_unidades": 5}, {"id_producto": 924564, "cantidad_unidades": 9}, {"id_producto": 697399, "cantidad_unidades": 2}, {"id_producto": 726072, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Celestina Laureano', '2026-08-25', '[{"id_producto": 828965, "cantidad_unidades": 7}, {"id_producto": 181850, "cantidad_unidades": 9}, {"id_producto": 616123, "cantidad_unidades": 14}, {"id_producto": 924564, "cantidad_unidades": 19}, {"id_producto": 610090, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Ismael Bétancourt', '2026-04-22', '[{"id_producto": 808211, "cantidad_unidades": 5}, {"id_producto": 922695, "cantidad_unidades": 4}, {"id_producto": 184778, "cantidad_unidades": 9}, {"id_producto": 328507, "cantidad_unidades": 16}, {"id_producto": 162962, "cantidad_unidades": 4}]', @id_orden);
CALL sp__CrearOrden('Raimundo Bustos', '2026-08-21', '[{"id_producto": 149345, "cantidad_unidades": 2}, {"id_producto": 808211, "cantidad_unidades": 13}, {"id_producto": 184778, "cantidad_unidades": 4}, {"id_producto": 184100, "cantidad_unidades": 3}, {"id_producto": 278407, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Bryssa Lovato', '2026-10-08', '[{"id_producto": 697399, "cantidad_unidades": 14}, {"id_producto": 808211, "cantidad_unidades": 13}, {"id_producto": 241384, "cantidad_unidades": 17}, {"id_producto": 100754, "cantidad_unidades": 10}, {"id_producto": 313886, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Alvarita Escobedo', '2026-03-28', '[{"id_producto": 100754, "cantidad_unidades": 16}, {"id_producto": 886036, "cantidad_unidades": 14}, {"id_producto": 617885, "cantidad_unidades": 5}, {"id_producto": 610090, "cantidad_unidades": 3}, {"id_producto": 278407, "cantidad_unidades": 15}]', @id_orden);
CALL sp__CrearOrden('Gualterio Santiago', '2026-05-29', '[{"id_producto": 603739, "cantidad_unidades": 3}, {"id_producto": 179398, "cantidad_unidades": 17}, {"id_producto": 162962, "cantidad_unidades": 18}, {"id_producto": 561036, "cantidad_unidades": 9}, {"id_producto": 278407, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Constanza Covarrubias', '2026-03-22', '[{"id_producto": 922695, "cantidad_unidades": 13}, {"id_producto": 617885, "cantidad_unidades": 19}, {"id_producto": 697399, "cantidad_unidades": 14}, {"id_producto": 513560, "cantidad_unidades": 18}, {"id_producto": 185673, "cantidad_unidades": 10}]', @id_orden);
CALL sp__CrearOrden('Calida Estévez', '2026-06-30', '[{"id_producto": 916827, "cantidad_unidades": 16}, {"id_producto": 931434, "cantidad_unidades": 5}, {"id_producto": 185673, "cantidad_unidades": 2}, {"id_producto": 340702, "cantidad_unidades": 8}, {"id_producto": 531563, "cantidad_unidades": 11}]', @id_orden);
CALL sp__CrearOrden('Felisa Vega', '2026-07-16', '[{"id_producto": 828965, "cantidad_unidades": 11}, {"id_producto": 278407, "cantidad_unidades": 18}, {"id_producto": 227623, "cantidad_unidades": 3}, {"id_producto": 531563, "cantidad_unidades": 14}, {"id_producto": 120276, "cantidad_unidades": 13}]', @id_orden);
CALL sp__CrearOrden('Mani Parra', '2026-05-08', '[{"id_producto": 561036, "cantidad_unidades": 10}, {"id_producto": 497296, "cantidad_unidades": 2}, {"id_producto": 886036, "cantidad_unidades": 7}, {"id_producto": 808211, "cantidad_unidades": 10}, {"id_producto": 777155, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Carlos Franco', '2026-02-04', '[{"id_producto": 162962, "cantidad_unidades": 6}, {"id_producto": 828965, "cantidad_unidades": 4}, {"id_producto": 922695, "cantidad_unidades": 9}, {"id_producto": 497296, "cantidad_unidades": 4}, {"id_producto": 531563, "cantidad_unidades": 9}]', @id_orden);
CALL sp__CrearOrden('Concepcion Alejandro', '2026-05-10', '[{"id_producto": 924564, "cantidad_unidades": 14}, {"id_producto": 650727, "cantidad_unidades": 12}, {"id_producto": 533991, "cantidad_unidades": 8}, {"id_producto": 184778, "cantidad_unidades": 8}, {"id_producto": 149345, "cantidad_unidades": 14}]', @id_orden);
CALL sp__CrearOrden('Miguel Aguayo', '2026-09-28', '[{"id_producto": 931434, "cantidad_unidades": 11}, {"id_producto": 743103, "cantidad_unidades": 7}, {"id_producto": 162962, "cantidad_unidades": 18}, {"id_producto": 722727, "cantidad_unidades": 19}, {"id_producto": 184778, "cantidad_unidades": 18}]', @id_orden);
CALL sp__CrearOrden('Aureliana Jaramillo', '2026-03-29', '[{"id_producto": 241384, "cantidad_unidades": 8}, {"id_producto": 739969, "cantidad_unidades": 15}, {"id_producto": 828965, "cantidad_unidades": 15}, {"id_producto": 733497, "cantidad_unidades": 2}, {"id_producto": 722727, "cantidad_unidades": 17}]', @id_orden);
CALL sp__CrearOrden('Roberto Quintero de la cruz', '2026-02-07', '[{"id_producto": 531563, "cantidad_unidades": 3}, {"id_producto": 569432, "cantidad_unidades": 13}, {"id_producto": 808211, "cantidad_unidades": 14}, {"id_producto": 179398, "cantidad_unidades": 5}, {"id_producto": 886036, "cantidad_unidades": 3}]', @id_orden);
CALL sp__CrearOrden('Elvira Gracia', '2026-06-29', '[{"id_producto": 535407, "cantidad_unidades": 18}, {"id_producto": 227623, "cantidad_unidades": 19}, {"id_producto": 924564, "cantidad_unidades": 11}, {"id_producto": 739969, "cantidad_unidades": 19}, {"id_producto": 162962, "cantidad_unidades": 5}]', @id_orden);
CALL sp__CrearOrden('Elvio Morales', '2026-07-06', '[{"id_producto": 100754, "cantidad_unidades": 4}, {"id_producto": 931434, "cantidad_unidades": 15}, {"id_producto": 569432, "cantidad_unidades": 10}, {"id_producto": 571913, "cantidad_unidades": 10}, {"id_producto": 149345, "cantidad_unidades": 3}]', @id_orden);


--------------------
-- ETAPA 09: Definición de triggers de la Base de Datos.
--  Triggers para realizar operaciones y registros secundarios según eventos en la base de datos
--------------------

-- Trigger para actualizar el estado de una orden según las actualizaciones que se realicen a sus productos que la conforman
DELIMITER //
CREATE OR REPLACE TRIGGER trg__actualizar_estado_orden
AFTER UPDATE ON OrdenesProductos FOR EACH ROW
BEGIN 
    DECLARE _productos_orden_total INT;
    DECLARE _productos_orden_completadas INT;

    IF OLD.estado = 'PENDIENTE' AND NEW.estado = 'PROCESANDO' THEN 
        UPDATE Ordenes
        SET estado = 'PROCESANDO'
        WHERE id_orden = OLD.id_orden;
    ELSEIF OLD.estado = 'PROCESANDO' AND NEW.estado = 'COMPLETADA' THEN 
        SELECT COUNT(*) INTO _productos_orden_total
        FROM OrdenesProductos 
        WHERE id_orden = OLD.id_orden;

        SELECT COUNT(*) INTO _productos_orden_completadas
        FROM OrdenesProductos 
        WHERE id_orden = OLD.id_orden AND estado = 'COMPLETADA';

        IF _productos_orden_completadas = _productos_orden_total THEN 
            UPDATE Ordenes
            SET estado = 'COMPLETADA'
            WHERE id_orden = OLD.id_orden;

            UPDATE Ordenes
            SET fecha_completada = CURDATE()
            WHERE id_orden = OLD.id_orden;
        END IF;
    END IF;
END //
DELIMITER ;


-- Trigger para generar un historial de los mantenimientos aplicados a las estaciones de trabajo
DELIMITER //
CREATE OR REPLACE TRIGGER trg__actualizar_historial_mantenimiento
AFTER UPDATE ON EstacionesTrabajo FOR EACH ROW
BEGIN 
    IF OLD.condicion_funcionamiento = 'MANTENIMIENTO' AND NEW.condicion_funcionamiento = 'EXCELENTE' THEN
        INSERT INTO HistorialMantenimientoEstacionesTrabajo (id_estacion_trabajo, fecha_mantenimiento) 
        VALUES (NEW.id_estacion_trabajo, NEW.ultimo_mantenimiento);
    END IF;
END //
DELIMITER ;


