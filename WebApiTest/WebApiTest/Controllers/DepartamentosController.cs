using log4net;
using System;
using System.Web.Http;
using System.Data.SqlClient;

namespace WebApiTest.Controllers
{
    [RoutePrefix("api/departamentos")]
    public class DepartamentosController : ApiController
    {
        private readonly DatabaseHelper _db = new DatabaseHelper();
        private readonly ILog _log = LogManager.GetLogger(typeof(DepartamentosController));

        [HttpGet, Route("")]
        public IHttpActionResult GetAll()
        {
            try
            {
                return Ok(_db.GetDepartamentos());
            }
            catch (Exception ex)
            {
                _log.Error("Error al obtener departamentos", ex);
                return InternalServerError(ex);
            }
        }

        [HttpPost, Route("")]
        public IHttpActionResult Create(DepartamentoDto model)
        {
            if (model == null || string.IsNullOrWhiteSpace(model.Nombre))
                return BadRequest("Nombre obligatorio.");

            try
            {
                var id = _db.ExecuteCreateDepartamento(model.Nombre, model.Descripcion, model.IsActive);
                model.DepartamentoId = id;
                return Ok(model);
            }
            catch (SqlException ex)
            {
                _log.Error("Error SQL al crear departamento", ex);
                return BadRequest(ex.Message);
            }
            catch (Exception ex)
            {
                _log.Error("Error general al crear departamento", ex);
                return InternalServerError(ex);
            }
        }

        [HttpPut, Route("{id:int}")]
        public IHttpActionResult Update(int id, DepartamentoDto model)
        {
            if (model == null)
                return BadRequest("Modelo inválido.");

            try
            {
                _db.ExecuteUpdateDepartamento(id, model.Nombre, model.Descripcion, model.IsActive);
                return Ok();
            }
            catch (SqlException ex)
            {
                _log.Error($"Error SQL al actualizar departamento {id}", ex);
                return BadRequest(ex.Message);
            }
            catch (Exception ex)
            {
                _log.Error($"Error general al actualizar departamento {id}", ex);
                return InternalServerError(ex);
            }
        }
    }
}
