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
