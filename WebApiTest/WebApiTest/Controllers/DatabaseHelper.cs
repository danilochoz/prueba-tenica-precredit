using log4net;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace WebApiTest.Controllers
{
    public class DatabaseHelper
    {
        private readonly string _conn;
        private readonly ILog _log;

        public DatabaseHelper()
        {
            _conn = ConfigurationManager.ConnectionStrings["PerfilesDB"].ConnectionString;
            _log = LogManager.GetLogger(typeof(DatabaseHelper));
        }

        // Departamentos
        public int ExecuteCreateDepartamento(string nombre, string descripcion, bool isActive)
        {
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_CreateDepartamento", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@Nombre", nombre);
                    cmd.Parameters.AddWithValue("@Descripcion", (object)descripcion ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@IsActive", isActive);
                    var outId = new SqlParameter("@NewId", SqlDbType.Int) { Direction = ParameterDirection.Output };
                    cmd.Parameters.Add(outId);
                    cn.Open();
                    cmd.ExecuteNonQuery();
                    return (int)outId.Value;
                }
            }
            catch (SqlException ex)
            {
                _log.Error("Error SQL al crear departamento", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error("Error general al crear departamento", ex);
                throw;
            }
        }

        public void ExecuteUpdateDepartamento(int id, string nombre, string descripcion, bool isActive)
        {
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_UpdateDepartamento", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@DepartamentoId", id);
                    cmd.Parameters.AddWithValue("@Nombre", nombre);
                    cmd.Parameters.AddWithValue("@Descripcion", (object)descripcion ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@IsActive", isActive);
                    cn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex)
            {
                _log.Error($"Error SQL al actualizar departamento {id}", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error($"Error general al actualizar departamento {id}", ex);
                throw;
            }
        }

        public List<DepartamentoDto> GetDepartamentos()
        {
            var list = new List<DepartamentoDto>();
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_GetDepartamentos", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cn.Open();
                    using (var rdr = cmd.ExecuteReader())
                    {
                        while (rdr.Read())
                        {
                            list.Add(new DepartamentoDto
                            {
                                DepartamentoId = rdr.GetInt32(rdr.GetOrdinal("DepartamentoId")),
                                Nombre = rdr["Nombre"].ToString(),
                                Descripcion = rdr["Descripcion"] as string,
                                IsActive = (bool)rdr["IsActive"]
                            });
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                _log.Error("Error SQL al obtener departamentos", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error("Error general al obtener departamentos", ex);
                throw;
            }
            return list;
        }

        // Empleados
        public int ExecuteCreateEmpleado(EmpleadoDto model)
        {
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_CreateEmpleado", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@Nombres", model.Nombres);
                    cmd.Parameters.AddWithValue("@DPI", model.DPI);
                    cmd.Parameters.AddWithValue("@FechaNacimiento", model.FechaNacimiento);
                    cmd.Parameters.AddWithValue("@Sexo", model.Sexo);
                    cmd.Parameters.AddWithValue("@FechaIngreso", model.FechaIngreso);
                    cmd.Parameters.AddWithValue("@Direccion", (object)model.Direccion ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@NIT", (object)model.NIT ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@DepartamentoId", model.DepartamentoId);

                    var outId = new SqlParameter("@NewId", SqlDbType.Int) { Direction = ParameterDirection.Output };
                    cmd.Parameters.Add(outId);

                    cn.Open();
                    cmd.ExecuteNonQuery();

                    return (int)outId.Value;
                }
            }
            catch (SqlException ex)
            {
                _log.Error("Error SQL al crear empleado", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error("Error general al crear empleado", ex);
                throw;
            }
        }

        public void ExecuteUpdateEmpleado(int id, EmpleadoDto model)
        {
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_UpdateEmpleado", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@EmpleadoId", id);
                    cmd.Parameters.AddWithValue("@Nombres", model.Nombres);
                    cmd.Parameters.AddWithValue("@DPI", model.DPI);
                    cmd.Parameters.AddWithValue("@FechaNacimiento", model.FechaNacimiento);
                    cmd.Parameters.AddWithValue("@Sexo", model.Sexo);
                    cmd.Parameters.AddWithValue("@FechaIngreso", model.FechaIngreso);
                    cmd.Parameters.AddWithValue("@Direccion", (object)model.Direccion ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@NIT", (object)model.NIT ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@DepartamentoId", model.DepartamentoId);

                    cn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex)
            {
                _log.Error($"Error SQL al actualizar empleado {id}", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error($"Error general al actualizar empleado {id}", ex);
                throw;
            }
        }

        public List<dynamic> GetEmpleados(int? deptId, bool? isActive, DateTime? desde, DateTime? hasta)
        {
            var list = new List<dynamic>();
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_GetEmpleados", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@DepartamentoId", (object)deptId ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@IsActive", (object)isActive ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@FechaIngresoDesde", (object)desde ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@FechaIngresoHasta", (object)hasta ?? DBNull.Value);

                    cn.Open();
                    using (var rdr = cmd.ExecuteReader())
                    {
                        while (rdr.Read())
                        {
                            list.Add(new
                            {
                                EmpleadoId = (int)rdr["EmpleadoId"],
                                Nombres = rdr["Nombres"].ToString(),
                                DPI = rdr["DPI"].ToString(),
                                FechaNacimiento = (DateTime)rdr["FechaNacimiento"],
                                Sexo = rdr["Sexo"].ToString(),
                                FechaIngreso = (DateTime)rdr["FechaIngreso"],
                                Edad = Convert.ToInt32(rdr["Edad"]),
                                Direccion = rdr["Direccion"] as string,
                                NIT = rdr["NIT"] as string,
                                DepartamentoId = (int)rdr["DepartamentoId"],
                                DepartamentoNombre = rdr["DepartamentoNombre"].ToString(),
                                IsActive = (bool)rdr["IsActive"],
                                TiempoAnios = Convert.ToInt32(rdr["TiempoAnios"]),
                                TiempoMesesApprox = Convert.ToInt32(rdr["TiempoMesesApprox"])
                            });
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                _log.Error("Error SQL al obtener empleados", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error("Error general al obtener empleados", ex);
                throw;
            }
            return list;
        }

        public EmpleadoDto GetEmpleadoById(int id)
        {
            try
            {
                using (var cn = new SqlConnection(_conn))
                using (var cmd = new SqlCommand("dbo.sp_GetEmpleadoById", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@EmpleadoId", id);

                    cn.Open();
                    using (var rdr = cmd.ExecuteReader())
                    {
                        if (!rdr.Read()) return null;

                        return new EmpleadoDto
                        {
                            EmpleadoId = id,
                            Nombres = rdr["Nombres"].ToString(),
                            DPI = rdr["DPI"].ToString(),
                            FechaNacimiento = (DateTime)rdr["FechaNacimiento"],
                            Sexo = rdr["Sexo"].ToString(),
                            FechaIngreso = (DateTime)rdr["FechaIngreso"],
                            Edad = Convert.ToInt32(rdr["Edad"]),
                            Direccion = rdr["Direccion"] as string,
                            NIT = rdr["NIT"] as string,
                            DepartamentoId = (int)rdr["DepartamentoId"],
                            IsActive = (bool)rdr["IsActive"]
                        };
                    }
                }
            }
            catch (SqlException ex)
            {
                _log.Error($"Error SQL al obtener empleado por Id {id}", ex);
                throw;
            }
            catch (Exception ex)
            {
                _log.Error($"Error general al obtener empleado por Id {id}", ex);
                throw;
            }
        }
    }
}
