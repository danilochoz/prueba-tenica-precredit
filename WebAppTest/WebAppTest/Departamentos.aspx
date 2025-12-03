<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Departamentos.aspx.cs" Inherits="WebAppTest.Departamentos" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Departamentos</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" rel="stylesheet" />
</head>
<body class="container mt-4">
    <h2>Gestión de Departamentos</h2>
    <div class="card p-3 mb-3">
        <div class="form-row">
            <div class="form-group col-md-4">
                <label>Nombre</label>
                <input id="txtNombre" class="form-control" />
            </div>
            <div class="form-group col-md-6">
                <label>Descripción</label>
                <input id="txtDesc" class="form-control" />
            </div>
            <div class="form-group col-md-2">
                <label>Activo</label>
                <select id="selActivo" class="form-control">
                    <option value="1">Sí</option>
                    <option value="0">No</option>
                </select>
            </div>
        </div>
        <button id="btnGuardar" class="btn btn-primary">Guardar</button>
    </div>

    <h3>Listado</h3>
    <div id="listaDepartamentos"></div>

    <script>
        const baseUrl = "https://localhost:44396";
        const API = baseUrl + "/api/departamentos";
        async function load() {
            const res = await fetch(API);
            const data = await res.json();
            let html = '<table class="table table-bordered"><thead><tr><th>ID</th><th>Nombre</th><th>Activo</th></tr></thead><tbody>';
            data.forEach(d => html += `<tr><td>${d.DepartamentoId}</td><td>${d.Nombre}</td><td>${d.IsActive}</td></tr>`);
            html += '</tbody></table>';
            document.getElementById("listaDepartamentos").innerHTML = html;
        }
        document.addEventListener("DOMContentLoaded", load);
        document.getElementById("btnGuardar").addEventListener("click", async () => {
            const payload = {
                Nombre: txtNombre.value,
                Descripcion: txtDesc.value,
                IsActive: selActivo.value === "1"
            };
            const res = await fetch(API, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(payload)});
            if(res.ok){ alert('Guardado'); load(); } else { alert(await res.text()); }
        });
    </script>
</body>
</html>
