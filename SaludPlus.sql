-- Stephany Olaes --
-- 27/04/2026 --
-- La clínica "SaludPlus" necesita un sistema para gestionar sus pacientes. --
-- Implementación de CRUD --

-- creación de base de datos --
create database if not exists SaludPlus;
use SaludPlus;

-- creación de tablas --
create table if not exists pacientes(
id_paciente int primary key auto_increment,
nombre varchar(50) not null,
dni varchar(9) unique not null,
fecha_nacimiento date not null,
telefono varchar(20) not null,
email varchar(100)  not null,
alergias varchar(100),
num_visitas int
);

-- insert de valores --
insert into pacientes (nombre, dni, fecha_nacimiento, telefono, email, alergias, num_visitas) values
('Carlos García López',      '12345678A', '1985-03-15', '612345678', 'carlos.garcia@email.com',   'Penicilina',          3),
('María Fernández Ruiz',     '23456789B', '1990-07-22', '623456789', 'maria.fernandez@email.com', 'Polen, Ácaros',       7),
('José Martínez Sánchez',    '34567890C', '1978-11-08', '634567890', 'jose.martinez@email.com',   null,                  1),
('Ana López Jiménez',        '45678901D', '2000-01-30', '645678901', 'ana.lopez@email.com',       'Ibuprofeno',          5),
('Pedro Rodríguez González', '56789012E', '1965-09-14', '656789012', 'pedro.rodriguez@email.com', null,                  12),
('Laura Gómez Pérez',        '67890123F', '1993-04-25', '667890123', 'laura.gomez@email.com',     'Látex',               2),
('Miguel Díaz Torres',       '78901234G', '1988-12-03', '678901234', 'miguel.diaz@email.com',     'Mariscos, Frutos secos', 4),
('Elena Moreno Castro',      '89012345H', '1972-06-18', '689012345', 'elena.moreno@email.com',    null,                  9),
('Francisco Álvarez Romero', '90123456J', '1995-08-11', '690123456', 'fran.alvarez@email.com',    'Aspirina',            1),
('Isabel Navarro Serrano',   '01234567K', '1982-02-27', '601234567', 'isabel.navarro@email.com',  null,                  6);

-- operaciones CRUD --

-- CREATE Añadir nuevos pacientes (validar DNI y email) --
-- función para validar mail --
delimiter //
create function f_validar_email (p_email varchar (100))
returns boolean
begin
if p_email like '%_@__%.__%' then
return 1; -- si cumple estructura devuelve true --
else
return 0;
end if;
end //
delimiter ;

-- función para validar dni --
delimiter //
create function f_validar_dni(p_dni varchar(9))
returns int
begin
if length(p_dni) = 9 and substring(p_dni, 9, 1) between 'A' and 'Z' then
return 1;
else 
return 0;
end if;
end //
delimiter ;

-- CREATE stored procedure para añadir paciente --
delimiter //
create procedure sp_añadir_paciente(in p_nombre varchar(50), in p_dni varchar(9) , in p_fecha_nacimiento date , in p_telefono varchar(20), in p_email varchar(100))
begin
declare v_dni varchar(9);
declare exit handler for sqlexception select 'error';

/*validar si el paciente existe, comprobar duplicado de DNI*/
select dni into v_dni from pacientes where v_dni = p_dni;
if v_dni = p_dni then 
signal sqlstate '45000' set message_text = 'DNI ya existe';
end if;

/*validar si el valor del dni es correcto, 8 int y 1 char al final*/
if f_validar_dni(p_dni) = 0 then
signal sqlstate '45000' set message_text = 'DNI no válido';
end if;

/*validar si email tiene formato correcto*/
if f_validar_email(p_email) = 0 then
signal sqlstate '45000' set message_text = 'email no válido';
end if;

/*validar fecha no sea mayor a la actual*/
if p_fecha_nacimiento > curdate() then -- si es mayor sale del procedimiento y muestra mensaje --
signal sqlstate '45000' set message_text = 'fecha no válida';
end if;

-- insertar datos después de comprobar errores --
insert into pacientes (nombre, dni, fecha_nacimiento, telefono, email) values (p_nombre, p_dni , p_fecha_nacimiento , p_telefono, p_email);

end //
delimiter ;

-- READ Lectura de pacientes, como mínimo los tres métodos más solicitados. --
-- búsqueda por alergia --
create view v_por_alergia as 
select id_paciente, dni, nombre, alergias from pacientes;

-- búsqueda por edad --
create view v_por_edad as
select id_paciente, dni, nombre, timestampdiff(year, fecha_nacimiento, curdate()) as 'Edad' from pacientes;

-- búsqueda por número de consulatas --
create view v_consultas_por_paciente as
select id_paciente, dni, nombre, num_visitas from pacientes;

-- UPDATE  Modificar datos de un paciente (teléfono, email y alergias) --
delimiter //
create procedure sp_actualizar_datos (in p_dni varchar(9), in p_telefono varchar(20), in p_email varchar(100), in p_alergias varchar(100))
begin
declare v_dni varchar(9);
declare exit handler for sqlexception select 'error';

select dni into v_dni from pacientes where dni = p_dni;
if v_dni is null then
signal sqlstate '45000' set message_text = 'DNI no existe';
end if;

update pacientes set telefono = p_telefono, email = p_email, alergias = p_alergias where dni = p_dni;
end//
delimiter ;

-- DELETE Eliminar un producto por su id --
delimiter //
create procedure sp_eliminar_paciente (in p_id_paciente int)
begin
declare v_id_paciente int;
declare exit handler for sqlexception select 'error';

-- si no encuentra el id del paciente muestra mensaje --
select id_paciente into v_id_paciente from pacientes where id_paciente = p_id_paciente;
if v_id_paciente is null then
signal sqlstate '45000' set message_text = 'Paciente no existe';
end if;

delete from pacientes where id_paciente = p_id_paciente;

end//
delimiter ;

-- Funcionalidades adicionales --
-- añadir campo tipo_cliente --
alter table pacientes add tipo_cliente varchar(20);
delimiter //
create procedure sp_tipo_cliente ()
begin
-- declarar variables --
declare v_num_visitas int;
declare v_id_paciente int;
declare v_fin boolean default false;	
declare c_tipo cursor for select id_paciente, num_visitas from pacientes;
declare continue handler for not found set v_fin = true;

open c_tipo;
bucle : loop
fetch c_tipo into v_id_paciente, v_num_visitas;
if v_fin then 
leave bucle;
end if;

if v_num_visitas > 50 then 
update pacientes set tipo_cliente = 'Gold' where id_paciente = v_id_paciente;
end if;
if v_num_visitas between 1 and 50 then
update pacientes set tipo_cliente = 'Silver' where id_paciente = v_id_paciente;
end if;

if v_num_visitas = 0 then
delete from pacientes where id_paciente = v_id_paciente;
end if;
end loop;
end //
delimiter ;

-- CONSULTAS --
-- funciones --
select f_validar_dni('12345678B');
select f_validar_email('carlos.garcia@email.com');

-- create --
call sp_añadir_paciente('Juan Pérez', '11111111A', '1990-01-01', '611111111', 'juan.perez@email.com');

-- read --
select * from v_por_alergia;
select * from v_por_edad;
select * from v_consultas_por_paciente;

-- update --
call sp_actualizar_datos('11111111A', '699999999', 'nuevo.email@email.com', 'Penicilina');

-- delete --
call sp_eliminar_paciente(1);

-- tipo cliente --
call sp_tipo_cliente();
select id_paciente, nombre, num_visitas, tipo_cliente from pacientes;










