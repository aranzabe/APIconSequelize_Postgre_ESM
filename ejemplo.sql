-- --------------------------------------------------------
-- Tabla personas
-- --------------------------------------------------------
DROP TABLE IF EXISTS public.personas;

CREATE TABLE public.personas (
    dni character varying(10) PRIMARY KEY,
    nombre character varying(20) NOT NULL,
    clave character varying(20) NOT NULL,
    tfno character varying(20) NOT NULL,
    edad integer NOT NULL DEFAULT 18
);

-- Volcado de datos para personas
INSERT INTO public.personas (dni, nombre, clave, tfno, edad) VALUES
('12K', 'Jesús', '013', '555 661 022', 17),
('10A', 'Sergio', '123', '555 123 635', 23),
('4D', 'Víctor', '123', '555 128 3394', 43),
('13H', 'CarlosP', '1234', '555 238 392', 92),
('14F', 'Jaime', '4321', '555 238 272', 71),
('18U', 'JuanC', '1111', '555 238 492', 57),
('19I', 'CarlosR', '12', '555 353 445', 27),
('1A', 'Cristina', '123', '555 123 489', 31),
('1E', 'Alberto', '1234', '555 345 243', 39),
('200RE', 'Javier', '1234', '555 425 423', 15),
('20Z', 'Antonio', '', '555 272 332', 12),
('2B', 'José', '123', '555 234 352', 20),
('3C', 'José E', '3', '555 234 343', 30),
('5E', 'Diego', '4', '555 545 345', 42),
('6F', 'Noelia', '4', '555 345 436', 40),
('7G', 'Ramón', '5', '555 324 337', 51),
('8H', 'Marta', '1', '555 487 438', 37),
('90TE', 'Álvaro', '1234', '555 859 342', 52),
('999M', 'Marco', '1234', '555 263 891', 45),
('9I', 'Alfredo', '', '555 328 329', 19);

-- --------------------------------------------------------
-- Tabla roles
-- --------------------------------------------------------
DROP TABLE IF EXISTS public.roles;

CREATE TABLE public.roles (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    descripcion character varying(20) NOT NULL
);

-- Volcado de datos para roles
INSERT INTO public.roles (descripcion) VALUES
('Administrador'),
('Usuario');

-- --------------------------------------------------------
-- Tabla rolesasignados
-- --------------------------------------------------------
DROP TABLE IF EXISTS public.rolesasignados;

CREATE TABLE public.rolesasignados (
    idra integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dni_persona character varying(10) NOT NULL REFERENCES public.personas(dni) ON DELETE CASCADE ON UPDATE CASCADE,
    id_rol integer NOT NULL REFERENCES public.roles(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Volcado de datos para rolesasignados
INSERT INTO public.rolesasignados (dni_persona, id_rol) VALUES
('10A', 1),
('10A', 2),
('2B', 1),
('3C', 1),
('4D', 2),
('5E', 1),
('5E', 2),
('6F', 2),
('7G', 1),
('8H', 2),
('9I', 1),
('9I', 2),
('13H', 2);
