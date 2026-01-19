# Sequelize

Para usar PG lo primero:

```
npm uninstall mysql2
npm install pg pg-hstore
```

## 1️⃣ **Qué es Sequelize**

- **Sequelize** es un ORM (Object-Relational Mapping) para Node.js.
- Permite interactuar con bases de datos SQL (MySQL, PostgreSQL, SQLite, etc.) usando **objetos y métodos JS**, en lugar de escribir SQL puro.
- Proporciona:
    - Definición de **modelos** (tablas)
    - **Consultas** a través de métodos (`findAll`, `create`, `update`, `destroy`)
    - **Validaciones y tipos de datos**
    - **Asociaciones** entre tablas (`hasMany`, `belongsTo`, `belongsToMany`)
    - Manejo de **pools de conexión** y transacciones

---

## 2️⃣ **Conexión a la base de datos**

```kotlin
import { Sequelize } from "sequelize";
import dotenv from "dotenv";
import kleur from "kleur";
dotenv.config();

const db = new Sequelize(
  process.env.DB_DATABASE,
  process.env.DB_USER,
  process.env.DB_PASSWORD,
  {
    host: process.env.DB_HOST,
    dialect: "mysql",
    pool: { max: 5, min: 0, acquire: 30000, idle: 10000 },
    logging: false
  }
);

// Probar conexión
(async () => {
  try {
    await db.authenticate();
    console.log(kleur.blue().bold('🔵 Conexión con la BD establecida'));
  } catch (err) {
    console.error(kleur.red().bold('❌ Error en la conexión'), err);
  }
})();

// Cierre del pool al finalizar
process.on("SIGINT", async () => {
    try {
        await db.close();
        console.log(kleur.green().bold("✅ Conexiones cerradas correctamente"));
        process.exit(0);
    } catch (err) {
        console.error(kleur.red().bold("❌ Error cerrando conexiones"), err);
        process.exit(1);
    }
});

export default db;
```

**Notas:**

- `new Sequelize(...)` → crea el objeto Sequelize.
- `authenticate()` → prueba la conexión inicial.
- Pool: Sequelize mantiene varias conexiones abiertas y las reutiliza automáticamente.
- `db.close()` → cierra todas las conexiones.
- **`max`**
    - Número máximo de **conexiones abiertas simultáneamente** en el pool.
    - En este ejemplo: `max: 5` → nunca habrá más de 5 conexiones activas al mismo tiempo.
    - Si llegan más solicitudes y todas las conexiones están ocupadas, Sequelize espera hasta que alguna conexión se libere.
- **`min`**
    - Número mínimo de **conexiones que Sequelize mantiene abiertas en el pool**.
    - En este ejemplo: `min: 0` → el pool puede estar vacío si no hay consultas activas.
    - Si pones `min: 1`, siempre habrá al menos una conexión abierta aunque no haya consultas.
- **`acquire`**
    - Tiempo máximo (en **milisegundos**) que Sequelize espera para **obtener una conexión libre del pool** antes de tirar un error.
    - En este ejemplo: `acquire: 30000` → si todas las conexiones están ocupadas y ninguna se libera en 30 segundos, Sequelize lanza un error `Timeout acquiring connection`.
- **`idle`**
    - Tiempo máximo (en **milisegundos**) que una conexión puede estar **inactiva en el pool** antes de cerrarse automáticamente.
    - En este ejemplo: `idle: 10000` → si una conexión no se usa durante 10 segundos, Sequelize la cierra.
    - Esto ayuda a liberar recursos cuando hay poca actividad.

---

## **3️⃣ Definición de modelos**


### Persona

```javascript
import { DataTypes, Model } from "sequelize";
import db from "../database/connection.js";

class Persona extends Model {}

Persona.init(
  {
    dni: {
      type: DataTypes.STRING,
      primaryKey: true,
      allowNull: false,
      unique: true,
      validate: {
        notEmpty: { msg: "El DNI no puede estar vacío" },
      }
    },
    nombre: {
      type: DataTypes.STRING,
      allowNull: false,
      validate: {
        notEmpty: { msg: "El nombre es obligatorio" },
        len: { args: [2, 50], msg: "El nombre debe tener entre 2 y 50 caracteres" },
      },
    },
    clave: {
      type: DataTypes.STRING,
      allowNull: false,
      validate: {
        notEmpty: { msg: "La clave no puede estar vacía" },
        len: { args: [4, 100], msg: "La clave debe tener al menos 4 caracteres" },
      },
    },
    tfno: DataTypes.STRING, //Campo sin validaciones.
    edad: {
      type: DataTypes.INTEGER,
      validate: { min: 0, max: 150 }
    },
},
  {
    sequelize: db,
    tableName: "personas",
    modelName: "Persona",
    timestamps: false,
  }
);

export default Persona;

```


### Roles

```javascript
import { DataTypes, Model } from "sequelize";
import db from "../database/connection.js";

class Roles extends Model {}

Roles.init(
  {
    id: { type: DataTypes.BIGINT, 
      primaryKey: true,
      autoIncrement: true, // Esto genera "GENERATED AS IDENTITY" en PostgreSQL
    },
    descripcion: DataTypes.STRING,
  },
  {
    sequelize: db,
    tableName: "roles",
    modelName: "Roles",
    timestamps: false,
  }
);

export default Roles;

```


### RolesAsignados

```javascript
import { DataTypes, Model } from "sequelize";
import db from "../database/connection.js";

class RolesAsignados extends Model {}

RolesAsignados.init(
  {
    idra: {
      type: DataTypes.BIGINT,
      primaryKey: true,
      autoIncrement: true, // "GENERATED AS IDENTITY"
    },
    dni_persona: {
      type: DataTypes.STRING,
      allowNull: false,
      references: {
        model: "personas",
        key: "dni",
      },
      onUpdate: "CASCADE",
      onDelete: "CASCADE",
    },
    id_rol: {
      type: DataTypes.BIGINT,
      allowNull: false,
      references: {
        model: "roles",
        key: "id",
      },
      onUpdate: "CASCADE",
      onDelete: "CASCADE",
    },
  },
  {
    sequelize: db,
    tableName: "rolesasignados",
    modelName: "RolesAsignados",
    timestamps: false,
  }
);

export default RolesAsignados;
```

---

## **4️⃣ Asociaciones entre modelos**

```kotlin
import Persona from "./Persona.js";
import Roles from "./Roles.js";
import RolesAsignados from "./RolesAsignados.js";


//Definimos las asociaciones en esta carpeta para evitar referencias en bucle.
Persona.hasMany(RolesAsignados, {
  as: "rolesAsignados",
  foreignKey: "dni_persona",
});

Roles.hasMany(RolesAsignados, {
  as: "rolesAsignados",
  foreignKey: "id_rol",
});

RolesAsignados.belongsTo(Persona, {
  as: "persona",
  foreignKey: "dni_persona",
});

RolesAsignados.belongsTo(Roles, {
  as: "rol",
  foreignKey: "id_rol",
});

export default { Persona, Roles, RolesAsignados };

```

**Notas:**

- `hasMany` → relación 1 a N
- `belongsTo` → relación N a 1
- El atributo `as` define el **alias para incluirlo luego en consultas**.

---

## 5️⃣ **Servicio con Sequelize (CRUD básico)**

```kotlin
import Persona from "../models/Persona.js";
import RolesAsignados from "../models/RolesAsignados.js";
import Rol from "../models/Rol.js";

class PersonaService {

  async getListado() {
    return await Persona.findAll();
  }

  async getUsuario(dni) {
    const usuario = await Persona.findByPk(dni);
    if (!usuario) throw new Error("Usuario no encontrado");
    return usuario;
  }

  async registrarUsuario(body) {
    return await Persona.create(body);
  }

  async modificarUsuario(dni, body) {
    const usuario = await this.getUsuario(dni);
    return await usuario.update(body);
  }

  async borrarUsuario(dni) {
    const usuario = await this.getUsuario(dni);
    await usuario.destroy();
    return usuario;
  }

  async getRolesAsignadosDNITodos() {
    return await Persona.findAll({
      include: [
        { 
          model: RolesAsignados, 
          as: "rolesAsignados", 
          include: [{ model: Rol, as: "rol" }] 
        }
      ]
    });
  }
}

export default PersonaService;
```

---

## 6️⃣ Controlador con async/await

```kotlin
import PersonaService from "../database/PersonaService.js";
const service = new PersonaService();

export const usuariosGet = async (req, res) => {
  try {
    const listado = await service.getListado();
    res.status(200).json(listado);
  } catch {
    res.status(404).json({ msg: "No hay registros" });
  }
};

export const rolesAsignadosDNIGetAll = async (req, res) => {
  try {
    const listado = await service.getRolesAsignadosDNITodos();
    res.status(200).json(listado);
  } catch {
    res.status(404).json({ msg: "No hay registros" });
  }
};
```

**Notas:**

- `new PersonaService()` → solo crea un objeto JS, **no abre nuevas conexiones**, porque Sequelize reutiliza el pool.
- Todas las consultas usan **la misma instancia de Sequelize**.
 
&nbsp;

---



&nbsp;
 
&nbsp;
  
&nbsp;




# **Comparativa MySQL vs PostgreSQL**



## 🔹 mysql2 vs PostgreSQL (pg)

### 1️⃣ Filosofía general

| Aspecto          | MySQL                                | PostgreSQL                               |
| ---------------- | ------------------------------------ | ---------------------------------------- |
| Enfoque          | Rápido, simple, muy usado en hosting | Robusto, estándar SQL, orientado a datos |
| Cumplimiento SQL | Parcial                              | Muy alto (ANSI SQL)                      |
| Estrictez        | Más permisivo                        | Muy estricto                             |
| Uso típico       | Apps web simples / medianas          | Sistemas complejos / empresariales       |

👉 PostgreSQL **no perdona errores de datos**.

---

### 2️⃣ Autoincremento

| MySQL            | PostgreSQL              |                                 |
| ---------------- | ----------------------- | ------------------------------- |
| `AUTO_INCREMENT` | `GENERATED AS IDENTITY` |                                 |
| Tipo de columna  | `INT AUTO_INCREMENT`    | `INTEGER GENERATED AS IDENTITY` |

En Sequelize:

```js
autoIncrement: true
```

✔️ Funciona igual en ambos.

---

### 3️⃣ Claves foráneas

| MySQL                  | PostgreSQL                 |                 |
| ---------------------- | -------------------------- | --------------- |
| FK desactivables       | Sí (y a veces por defecto) | Siempre activas |
| Inserciones inválidas  | A veces permitidas         | ❌ Nunca         |
| Integridad referencial | Más laxa                   | Muy estricta    |

Ejemplo de error, si insertamos una asiganción de roles para una persona que no existe, falla:

```text
dni_persona = '11B' no existe → PostgreSQL falla
```

👉 En PostgreSQL **los datos deben ser coherentes**.

---

### 4️⃣ Tipos de datos

| Tipo    | MySQL             | PostgreSQL        |
| ------- | ----------------- | ----------------- |
| Texto   | `VARCHAR`, `TEXT` | `VARCHAR`, `TEXT` |
| Boolean | `TINYINT(1)`      | `BOOLEAN`         |
| JSON    | `JSON`            | `JSON`, `JSONB` ⭐ |
| Arrays  | ❌                 | ✅ Nativo          |
| Fechas  | Menos precisas    | Muy precisas      |

PostgreSQL gana claramente en tipos avanzados.

---

### 5️⃣ Rendimiento

| Escenario           | Mejor opción |
| ------------------- | ------------ |
| CRUD simple         | MySQL        |
| Consultas complejas | PostgreSQL   |
| Muchas relaciones   | PostgreSQL   |
| Lectura masiva      | MySQL        |
| Escrituras seguras  | PostgreSQL   |

👉 Para APIs REST con relaciones (`usuarios → roles → asignados`), PostgreSQL es mejor.

---

### 6️⃣ Transacciones

| Aspecto              | MySQL              | PostgreSQL |
| -------------------- | ------------------ | ---------- |
| Transacciones reales | Depende del engine | ✅ Siempre  |
| Rollback fiable      | A veces            | ✅ Siempre  |
| ACID                 | Parcial            | Completo   |

ACID es un conjunto de 4 propiedades fundamentales que garantizan que una base de datos sea confiable y segura, especialmente cuando usas transacciones (muy importante en PostgreSQL).
- Atomicity: Una transacción se ejecuta completa o no se ejecuta.
- Consistency: La BD pasa de un estado válido a otro estado válido.
- Isolation: Varias transacciones al mismo tiempo no se pisan y lo que una transacción hace, otra no lo ve hasta que se confirme.
- Durability: Una vez haces COMMIT, los datos sobreviven a caídas del sistema.

### ACID en la práctica (MySQL vs PostgreSQL)

| Propiedad    | MySQL                        | PostgreSQL    |
| ------------ | ---------------------------- | ------------- |
| Atomicidad   | Parcial (depende del engine) | ✅ Total       |
| Consistencia | Depende configuración        | ✅ Estricta    |
| Aislamiento  | Limitado                     | ✅ Avanzado    |
| Durabilidad  | Depende                      | ✅ Garantizada |


PostgreSQL es **mucho más confiable**.

---

### 7️⃣ Migraciones y mantenimiento

| Aspecto             | MySQL         | PostgreSQL     |
| ------------------- | ------------- | -------------- |
| Migrar datos        | Fácil         | Más estricto   |
| Errores silenciosos | Sí            | ❌ No           |
| Cambios de esquema  | Más permisivo | Muy controlado |

👉 PostgreSQL te obliga a **hacer bien las cosas desde el inicio**.

---

### 8️⃣ Uso con Sequelize

| Característica | MySQL     | PostgreSQL   |
| -------------- | --------- | ------------ |
| Compatibilidad | Excelente | Excelente    |
| Dialectos      | mysql     | postgres     |
| autoIncrement  | Sí        | Sí           |
| JSON           | Limitado  | Avanzado     |
| Subqueries     | Normales  | Muy potentes |

El código Sequelize **no cambia casi nada**.

---

### 9️⃣ Seguridad

| Aspecto | MySQL | PostgreSQL |
|------|------|
| Roles/usuarios | Básico | Muy granular |
| Permisos por tabla | Sí | Sí |
| Permisos por fila | ❌ | ✅ (RLS) |

PostgreSQL es superior en entornos multiusuario.

---

### Cuándo usar MySQL:

* Proyectos pequeños
* Hosting barato
* Apps sencillas
* Prototipos rápidos

---

### Regla rápida

> **Si los datos importan → PostgreSQL**

> **Si la velocidad de desarrollo importa → MySQL**

