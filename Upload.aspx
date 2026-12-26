<%@ Page Language="C#" %>
<%@ Import Namespace="System.Collections.Generic" %>
<%@ Import Namespace="System.Configuration" %>
<%@ Import Namespace="System.Globalization" %>
<%@ Import Namespace="System.IO" %>
<%@ Import Namespace="System.Text.RegularExpressions" %>
<script runat="server">
class Manifest
{
    public string Id, Yard, Operator, Cargo, Status, Trace;
    public DateTime Registered;
}

static readonly DateTime ShiftDay = new DateTime(2026, 12, 22);
static readonly DateTime LiveFrom = new DateTime(2026, 12, 1);
const string RotationFile = @"C:\ProgramData\NVLogRotate\public\last-run.txt";

static DateTime OnCurrentShift(DateTime value)
{
    if (value < LiveFrom)
    {
        return value;
    }
    return value.AddDays((DateTime.UtcNow.AddMinutes(-40).Date - ShiftDay).Days);
}

static List<Manifest> ReadQueue(string path, out bool incomplete)
{
    incomplete = false;
    List<Manifest> queue = new List<Manifest>();
    try
    {
        string[] lines = File.ReadAllLines(path);
        if (lines.Length == 0 || lines[0] != "manifest_id;registered_utc;yard;operator;cargo_class;status;catalog_ref;trace")
        {
            incomplete = true;
            return queue;
        }
        for (int i = 1; i < lines.Length; i++)
        {
            string[] cell = lines[i].Split(';');
            DateTime registered;
            if (cell.Length != 8 || !DateTime.TryParseExact(cell[1], "yyyy-MM-dd'T'HH:mm'Z'", CultureInfo.InvariantCulture,
                DateTimeStyles.AssumeUniversal | DateTimeStyles.AdjustToUniversal, out registered))
            {
                incomplete = true;
                continue;
            }
            Manifest row = new Manifest();
            row.Id = cell[0];
            row.Registered = OnCurrentShift(registered);
            row.Yard = cell[2];
            row.Operator = cell[3];
            row.Cargo = cell[4];
            row.Status = cell[5];
            row.Trace = cell[5] == "CLEARED" ? "Archived -> SRV02 (Cat " + cell[6] + ")" : cell[7];
            queue.Add(row);
        }
    }
    catch (IOException)
    {
        incomplete = true;
    }
    catch (UnauthorizedAccessException)
    {
        incomplete = true;
    }
    return queue;
}

static string LabelFor(string status)
{
    switch (status)
    {
        case "CLEARED": return "label-success";
        case "ARCHIVED_RO": return "label-archive";
        case "ERR_TIMEOUT": return "label-danger";
        case "PROCESSING": return "label-info";
        default: return "label-warning";
    }
}

static bool ReadRotation(out DateTime finished, out int files)
{
    finished = DateTime.MinValue;
    files = 0;
    try
    {
        string[] part = File.ReadAllText(RotationFile).Trim().Split(';');
        return part.Length == 2
            && int.TryParse(part[1], NumberStyles.None, CultureInfo.InvariantCulture, out files)
            && DateTime.TryParseExact(part[0], "yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture,
                DateTimeStyles.AssumeUniversal | DateTimeStyles.AdjustToUniversal, out finished);
    }
    catch (IOException)
    {
        return false;
    }
    catch (UnauthorizedAccessException)
    {
        return false;
    }
}

static string BaseName(string sent)
{
    string name = sent ?? "";
    return name.Substring(name.LastIndexOfAny(new char[] { '/', '\\' }) + 1).TrimEnd('.', ' ');
}

static string Problem(string english, string spanish)
{
    return "<div class='alert alert-error'>&#10008; <span data-es='" + spanish + "'>" + english + "</span></div>";
}

string Receive()
{
    HttpPostedFile file = Request.Files[0];
    string name = BaseName(file.FileName);
    if (name.Length == 0 || file.ContentLength == 0)
    {
        return Problem("No file selected or file is empty.", "No hay archivo seleccionado o está vacío.");
    }
    if (name.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0 || name.IndexOfAny(new char[] { '<', '>', ':', '"', '|', '?', '*' }) >= 0)
    {
        return Problem("File name contains invalid characters.", "El nombre del archivo contiene caracteres no válidos.");
    }
    if (name.Length > 120)
    {
        return Problem("File name is longer than 120 characters.", "El nombre del archivo supera los 120 caracteres.");
    }
    if (string.Equals(name, "web.config", StringComparison.OrdinalIgnoreCase))
    {
        return Problem("That file name is reserved by the server.", "Ese nombre de archivo está reservado por el servidor.");
    }
    try
    {
        file.SaveAs(Path.Combine(Server.MapPath("~/uploads"), name));
    }
    catch (Exception failure)
    {
        System.Diagnostics.Trace.TraceError("NVDocuStream upload: " + failure.GetType().Name);
        return Problem("Upload failed. Please contact IT support.", "No se pudo guardar el archivo. Contactar a soporte TI.");
    }
    string batch = Request.Form["batch"] ?? "";
    if (!Regex.IsMatch(batch, "^NV-[0-9]{5}\\z"))
    {
        batch = "-";
    }
    return "<div class='alert alert-success'>&#10004; <span data-es='Documento recibido'>Document uploaded successfully</span> <strong>" + Server.HtmlEncode(name) + "</strong><br />"
        + "<span data-es='Lote'>Batch</span> " + batch + " &middot; "
        + Math.Max(1, (file.ContentLength + 1023L) / 1024).ToString(CultureInfo.InvariantCulture) + " KB &middot; "
        + DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture) + " UTC</div>";
}
</script>
<%
string siteName = ConfigurationManager.AppSettings["SITE_NAME"] ?? "NVDocuStream";
string siteTagline = ConfigurationManager.AppSettings["SITE_TAGLINE"] ?? "Shift Portal";
string footerLabel = ConfigurationManager.AppSettings["FOOTER_LABEL"] ?? "NVDocuStream 2.4.11-hotfix3";
string msg = Request.Files.Count > 0 ? Receive() : "";
bool incomplete;
List<Manifest> queue = ReadQueue(Server.MapPath("~/App_Data/manifests.csv"), out incomplete);
string shiftDate = OnCurrentShift(ShiftDay).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
DateTime rotated;
int rotatedFiles;
bool rotationKnown = ReadRotation(out rotated, out rotatedFiles);
bool rotationLate = rotationKnown && DateTime.UtcNow - rotated > TimeSpan.FromMinutes(15);
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <meta name="description" content="<%= Server.HtmlEncode(footerLabel) %>" />
  <title><%= Server.HtmlEncode(siteName) %> &mdash; <%= Server.HtmlEncode(siteTagline) %></title>
  <link rel="icon" href="favicon.ico" sizes="32x32" />
  <link rel="stylesheet" href="css/portal.css" />
  <script src="js/portal.js" defer></script>
</head>
<body>
  <header class="navbar-inverse">
    <img src="images/nv_logo_2021_rebrand.png" width="162" height="36" alt="NorthVane Logistics &amp; Custody" />
    <h1>NVDocuStream <span data-es="Portal de guardia">Shift Portal</span></h1>
    <nav>
      <a href="#queue" data-es="1. Cola de manifiestos">1. Shift Manifest Queue</a>
      <a href="#validator" data-es="2. Validador de lotes">2. Customs Batch Validator</a>
      <a href="#rotation" data-es="3. Sellos y LogRotate">3. Stamp &amp; LogRotate Status</a>
    </nav>
    <div class="languages">
      <button type="button" lang="en" title="English">EN</button>
      <button type="button" lang="es" title="Español">ES</button>
    </div>
  </header>
  <aside class="notice">
    <div>
      <strong data-es="AVISO DE OPERACIONES (l.chen)">OPS NOTICE (l.chen)</strong>
      <span data-es="Completar la carga de validadores aduaneros antes del cambio de turno.">Do NOT leave half-uploaded customs validators open during shift change.</span>
      <span>INC-4602 / PdfSharp 1.32</span>
    </div>
    <span><span data-es="Usuario">User</span> &middot; <%= Server.HtmlEncode(Request.ServerVariables["AUTH_USER"] != "" ? Request.ServerVariables["AUTH_USER"] : "Anonymous") %></span>
  </aside>
  <main>
    <section class="panel" id="view-queue" aria-labelledby="queue-title">
      <div class="panel-heading">
        <h2 id="queue-title" data-es="Manifiestos aduaneros &mdash; Tacoma / Houston / Laredo">Bonded Manifests &mdash; Tacoma / Houston / Laredo</h2>
        <span><%= shiftDate %> &middot; <span data-es="Turno nocturno">Night Shift</span></span>
      </div>
      <div class="panel-body">
        <% if (incomplete) { %>
        <div role="alert" class="alert alert-error" data-es="No se pudo leer la cola completa. Volver a cargar la página o contactar con soporte de TI.">The full queue could not be read. Reload the page or contact IT support.</div>
        <% } %>
        <div class="filters">
          <label><span data-es="Patio">Yard</span>
            <select id="yard"><option value="" data-es="Todos los patios">All yards</option></select>
          </label>
          <label><span data-es="Sincronización SRV02">SRV02 sync</span>
            <select id="sync">
              <option value="" data-es="Todos los estados">All states</option>
              <option value="CLEARED" data-es="Sincronizados">Synced</option>
              <option value="pending" data-es="Pendientes">Pending</option>
              <option value="ARCHIVED_RO" data-es="Solo lectura">Read-only</option>
            </select>
          </label>
          <label><span data-es="Buscar">Search</span>
            <input type="search" id="search" maxlength="60" />
          </label>
          <span role="status"><b id="count"><%= queue.Count %></b> <span data-es="registros">records</span></span>
        </div>
        <div class="table-responsive" tabindex="0" role="region" aria-labelledby="queue-title">
          <table class="table-bordered table-condensed">
            <thead>
              <tr>
              <th scope="col" data-es="Manifiesto">Manifest ID</th>
              <th scope="col" data-es="Fecha y hora UTC">UTC Timestamp</th>
              <th scope="col" data-es="Patio">Yard</th>
              <th scope="col" data-es="Operador">Operator</th>
              <th scope="col" data-es="Clase">Class</th>
              <th scope="col" data-es="Estado">Status</th>
              <th scope="col" data-es="Traza interna / Referencia">Internal Trace / Cross-Ref</th>
              </tr>
            </thead>
            <tbody>
            <% foreach (Manifest row in queue) { %>
            <tr>
              <th scope="row"><%= Server.HtmlEncode(row.Id) %></th><td><%= row.Registered.ToString("yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture) %></td><td><%= Server.HtmlEncode(row.Yard) %></td><td><%= Server.HtmlEncode(row.Operator) %></td><td><%= Server.HtmlEncode(row.Cargo) %></td>
              <td><span class="label <%= LabelFor(row.Status) %>"><%= Server.HtmlEncode(row.Status) %></span></td><td><%= Server.HtmlEncode(row.Trace) %></td>
            </tr>
            <% } %>
            </tbody>
          </table>
        </div>
        <div class="pager">
          <button type="button" id="prev" data-es="Anterior">Previous</button>
          <span><span data-es="Página">Page</span> <b id="page">1</b> / <b id="pages">1</b></span>
          <button type="button" id="next" data-es="Siguiente">Next</button>
        </div>
        <p id="empty" hidden data-es="No hay manifiestos para los filtros seleccionados.">No manifests match the selected filters.</p>
      </div>
    </section>
    <section class="panel" id="view-validator" aria-labelledby="validator-title">
      <div class="panel-heading">
        <h2 id="validator-title" data-es="Validación de lotes aduaneros">Customs Batch Validator</h2>
        <span data-es="Despacho de patio">Yard dispatch</span>
      </div>
      <div class="panel-body split">
        <div>
          <div id="result" role="status"><%= msg %></div>
          <div class="well">
            <form method="post" enctype="multipart/form-data">
              <label for="batch" data-es="Lote de manifiestos (referencia)">Manifest Batch ID (reference)</label>
              <select name="batch" id="batch" data-selected="<%= Server.HtmlEncode(Request.Form["batch"]) %>"></select>
              <p id="batch-details" aria-live="polite"></p>
              <label for="attachment" data-es="Transformación o adjunto del agente">Broker Transform / Attachment</label>
              <input type="file" name="f" id="attachment" required />
              <p id="attachment-limit" data-es="Tamaño máximo: 64 MB">Maximum size: 64 MB</p>
              <button type="submit" class="btn" data-es="Subir documento">Upload Document</button>
              <span id="uploading" role="status" hidden data-es="Enviando documento…">Uploading document…</span>
            </form>
          </div>
        </div>
        <figure>
          <figcaption data-es="Sello de referencia">Reference Stamp</figcaption>
          <img src="images/customs_stamp_preview.png" width="280" height="120" alt="Laredo Yard 4 &middot; Cleared for transit" />
        </figure>
      </div>
    </section>
    <section class="panel" id="view-rotation" aria-labelledby="rotation-title">
      <div class="panel-heading">
        <h2 id="rotation-title" data-es="Mantenimiento local y rotación de registros">Local Maintenance &amp; Log Rotation Diagnostics</h2>
        <span data-es="Solo lectura">Read-only</span>
      </div>
      <div class="panel-body diagnostics">
        <p><span data-es="Tarea programada">Scheduled task</span> &middot; <strong>NVLogRotate</strong>
          <% if (!rotationKnown) { %><span class="label label-archive" data-es="SIN REGISTRO">NO RECORD</span>
          <% } else if (rotationLate) { %><span class="label label-warning" data-es="ATRASADA">LATE</span>
          <% } else { %><span class="label label-success">OK</span><% } %>
        </p>
        <% if (rotationKnown) { %>
        <p><strong data-es="Última ejecución">Last run</strong> &middot; <%= rotated.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture) %> UTC</p>
        <p><strong data-es="Registros web conservados">Web logs retained</strong> &middot; <%= rotatedFiles %></p>
        <% } else { %>
        <p data-es="No se dispone de un informe de ejecución.">No run report is available.</p>
        <% } %>
        <a href="Upload.aspx?view=rotation#rotation" data-es="Actualizar estado">Refresh status</a>
      </div>
    </section>
  </main>
  <footer>NVDocuStream 2.4.11-hotfix3 (Build 20241009.2) &nbsp;|&nbsp; NorthVane Logistics &amp; Bonded Custody &nbsp;|&nbsp; <span data-es="Uso interno">Internal use</span></footer>
</body>
</html>
