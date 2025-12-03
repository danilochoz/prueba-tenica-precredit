using log4net;
using System;
using System.Web.Http;
using System.Data.SqlClient;

namespace WebApiTest.Controllers
{
    [RoutePrefix("api/empleados")]
    public class EmpleadosController : ApiController
    {
        private readonly DatabaseHelper _db = new DatabaseHelper();
        private readonly ILog _log = LogManager.GetLogger(typeof(EmpleadosController));

        [HttpGet, Route("")]
        public IHttpActionResult GetAll(int? departamentoId = null, bool? isActive = null,
                                        DateTime? fechaDesde = null, DateTime? fechaHasta = null)
        {
            try
            {
                return Ok(_db.GetEmpleados(departamentoId, isActive, fechaDesde, fechaHasta));
            }
            catch (Exception ex)
            {
                _log.Error("Error al obtener empleados", ex);
                return InternalServerError(ex);
            }
        }

        [HttpGet, Route("{id:int}")]
        public IHttpActionResult GetById(int id)
        {
            try
            {
                var emp = _db.GetEmpleadoById(id);
                if (emp == null) return NotFound();
                return Ok(emp);
            }
            catch (Exception ex)
            {
                _log.Error($"Error al obtener empleado {id}", ex);
                return InternalServerError(ex);
            }
        }

        [HttpPost, Route("")]
        public IHttpActionResult Create(EmpleadoDto model)
        {
            if (model == null)
                return BadRequest("Modelo inválido.");

            try
            {
                var id = _db.ExecuteCreateEmpleado(model);
                model.EmpleadoId = id;
                return Ok(model);
            }
            catch (SqlException ex)
            {
                _log.Error("Error SQL al crear empleado", ex);
                return BadRequest(ex.Message);
            }
            catch (Exception ex)
            {
                _log.Error("Error general al crear empleado", ex);
                return InternalServerError(ex);
            }
        }

        [HttpPut, Route("{id:int}")]
        public IHttpActionResult Update(int id, EmpleadoDto model)
        {
            if (model == null)
                return BadRequest("Modelo inválido.");

            try
            {
                _db.ExecuteUpdateEmpleado(id, model);
                return Ok();
            }
            catch (SqlException ex)
            {
                _log.Error($"Error SQL al actualizar empleado {id}", ex);
                return BadRequest(ex.Message);
            }
            catch (Exception ex)
            {
                _log.Error($"Error general al actualizar empleado {id}", ex);
                return InternalServerError(ex);
            }
        }
    }
}
