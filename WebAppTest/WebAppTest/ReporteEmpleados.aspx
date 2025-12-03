<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ReporteEmpleados.aspx.cs" Inherits="WebAppTest.ReporteEmpleados" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <title>Reporte de Empleados</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" rel="stylesheet" />
</head>
<body class="container mt-4">
    <h2>Reporte de Empleados</h2>
    <div class="card p-3 mb-3">
        <div class="form-row">
            <div class="form-group col-md-3">
                <label>Departamento</label>
                <select id="fDepto" class="form-control"></select>
            </div>
            <div class="form-group col-md-2">
                <label>Estatus</label>
                <select id="fEstado" class="form-control">
                    <option value="">Todos</option><option value="1">Activo</option><option value="0">Inactivo</option>
                </select>
            </div>
            <div class="form-group col-md-3">
                <label>Ingreso desde</label>
                <input id="fDesde" type="date" class="form-control" />
            </div>
            <div class="form-group col-md-3">
                <label>Ingreso hasta</label>
                <input id="fHasta" type="date" class="form-control" />
            </div>
            <div class="form-group col-md-1 align-self-end">
                <button id="btnFiltrar" class="btn btn-secondary">Filtrar</button>
            </div>
        </div>
    </div>

    <div id="tablaReporte"></div>

    <script type="text/javascript">

        const baseUrl = "https://localhost:44396";

        document.addEventListener("DOMContentLoaded", () => loadDepartamentos());
        async function loadDepartamentos() {            
            const res = await fetch(baseUrl + "/api/departamentos");            
            const data = await res.json();
            fDepto.innerHTML = "<option value=''>Todos</option>";
            data.forEach(d => { const o = document.createElement('option'); o.value = d.DepartamentoId; o.text = d.Nombre; fDepto.appendChild(o); });
        }
        btnFiltrar.addEventListener("click", async () => {
            let url = baseUrl + "/api/empleados?";
            if (fDepto.value) url += `departamentoId=${fDepto.value}&`;
            if (fEstado.value !== "") url += `isActive=${fEstado.value}&`;
            if (fDesde.value) url += `fechaDesde=${fDesde.value}&`;
            if (fHasta.value) url += `fechaHasta=${fHasta.value}&`;
            const res = await fetch(url);
            const data = await res.json();
            let html = '<table class="table table-striped"><thead><tr><th>Nombre</th><th>Depto</th><th>Edad</th><th>Ingreso</th><th>Años</th><th>Meses</th><th>Estado</th></tr></thead><tbody>';
            data.forEach(e => {
                html += `<tr>
                    <td>${e.Nombres}</td>
                    <td>${e.DepartamentoNombre}</td>
                    <td>${e.Edad}</td>
                    <td>${new Date(e.FechaIngreso).toLocaleDateString()}</td>
                    <td>${e.TiempoAnios || e.AñosLaborados || 0}</td>
                    <td>${e.TiempoMesesApprox || e.MesesLaborados || 0}</td>
                    <td>${e.IsActive ? 'Activo' : 'Inactivo'}</td>
                </tr>`;
            });
            html += '</tbody></table>';
            tablaReporte.innerHTML = html;
        });
    </script>
</body>
</html>
