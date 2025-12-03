<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Empleados.aspx.cs" Inherits="WebAppTest.Empleados" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Empleados</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" rel="stylesheet" />
</head>
<body class="container mt-4">
    <h2>Gestión de Empleados</h2>
    <div class="card p-3 mb-3">
        <div class="form-row">
            <div class="form-group col-md-4">
                <label>Nombres</label>
                <input id="txtNombre" class="form-control" />
            </div>
            <div class="form-group col-md-3">
                <label>DPI</label>
                <input id="txtDPI" class="form-control" />
            </div>
            <div class="form-group col-md-3">
                <label>NIT</label>
                <input id="txtNIT" class="form-control" />
            </div>
            <div class="form-group col-md-2">
                <label>Sexo</label>
                <select id="selSexo" class="form-control"><option value="M">M</option><option value="F">F</option></select>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group col-md-4">
                <label>Fecha Nacimiento</label>
                <input id="dtNacimiento" type="date" class="form-control" />
            </div>
            <div class="form-group col-md-2">
                <label>Edad</label>
                <input id="txtEdad" class="form-control" readonly />
            </div>
            <div class="form-group col-md-3">
                <label>Fecha Ingreso</label>
                <input id="dtIngreso" type="date" class="form-control" />
            </div>
            <div class="form-group col-md-3">
                <label>Departamento</label>
                <select id="selDepto" class="form-control"></select>
            </div>
        </div>
        <button id="btnGuardar" class="btn btn-primary">Guardar</button>
    </div>

    <script>
        const baseUrl = "https://localhost:44396";
        const API = baseUrl + "/api/empleados";
        async function cargarDepartamentos() {
            const res = await fetch(baseUrl + "/api/departamentos");
            const data = await res.json();
            selDepto.innerHTML = '';
            data.forEach(d => { const o = document.createElement('option'); o.value = d.DepartamentoId; o.text = d.Nombre; selDepto.appendChild(o); });
        }
        function calcularEdad(f) {
            if(!f) return '';
            const b = new Date(f); const t = new Date();
            let e = t.getFullYear() - b.getFullYear();
            if (t.getMonth() < b.getMonth() || (t.getMonth()===b.getMonth() && t.getDate()<b.getDate())) e--;
            return e;
        }
        document.addEventListener("DOMContentLoaded", () => { cargarDepartamentos(); dtNacimiento.addEventListener('change', ()=> txtEdad.value = calcularEdad(dtNacimiento.value)); });
        btnGuardar.addEventListener("click", async () => {
            const payload = {
                Nombres: txtNombre.value,
                DPI: txtDPI.value,
                NIT: txtNIT.value || null,
                FechaNacimiento: dtNacimiento.value,
                FechaIngreso: dtIngreso.value,
                Sexo: selSexo.value,
                Direccion: null,
                DepartamentoId: parseInt(selDepto.value)
            };
            const res = await fetch(API, {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify(payload)});
            if(res.ok){ alert('Empleado creado'); } else { alert(await res.text()); }
        });
    </script>
</body>
</html>

