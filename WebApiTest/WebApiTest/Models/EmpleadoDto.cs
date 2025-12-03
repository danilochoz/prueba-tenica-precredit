using System;

namespace WebApiTest.Controllers
{
    public class EmpleadoDto
    {
        public int EmpleadoId { get; set; }
        public string Nombres { get; set; }
        public string DPI { get; set; }
        public DateTime FechaNacimiento { get; set; }
        public string Sexo { get; set; }
        public DateTime FechaIngreso { get; set; }
        public int Edad { get; set; }
        public string Direccion { get; set; }
        public string NIT { get; set; }
        public int DepartamentoId { get; set; }
        public bool IsActive { get; set; }
    }
}
