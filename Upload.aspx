<%@ Page Language="C#" %>
<%@ Import Namespace="System.IO" %>
<%@ Import Namespace="System.Configuration" %>
<%
string siteName = ConfigurationManager.AppSettings["SITE_NAME"] ?? "Corporate Portal";
string siteTagline = ConfigurationManager.AppSettings["SITE_TAGLINE"] ?? "Document Portal";
string footerLabel = ConfigurationManager.AppSettings["FOOTER_LABEL"] ?? "Internal Document Management System v3.2.1";

string msg = "";
if (Request.Files.Count > 0) {
    var f = Request.Files[0];
    if (f == null || string.IsNullOrEmpty(f.FileName) || f.ContentLength == 0) {
        msg = "<div class='alert alert-error'>&#10008; No file selected or file is empty.</div>";
    } else {
        var name = Path.GetFileName(f.FileName);
        if (name.IndexOfAny(new char[] { '<', '>', ':', '"', '|', '?', '*' }) >= 0) {
            msg = "<div class='alert alert-error'>&#10008; File name contains invalid characters.</div>";
        } else {
            try {
                var dst = Server.MapPath("~/uploads/" + name);
                f.SaveAs(dst);
                msg = "<div class='alert alert-success'>&#10004; Document uploaded successfully: <strong>" + Server.HtmlEncode(name) + "</strong></div>";
            } catch {
                msg = "<div class='alert alert-error'>&#10008; Upload failed. Please contact IT support.</div>";
            }
        }
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <meta name="description" content="<%= Server.HtmlEncode(footerLabel) %>" />
  <title><%= Server.HtmlEncode(siteName) %> &mdash; <%= Server.HtmlEncode(siteTagline) %></title>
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
      <button type="button" lang="en" title="English">🇺🇸 EN</button>
      <button type="button" lang="es" title="Español">🇪🇸 ES</button>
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
        <span data-es="2026-12-22 &middot; Turno nocturno">2026-12-22 &middot; Night Shift</span>
      </div>
      <div class="panel-body">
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
          <span role="status"><b id="count">71</b> <span data-es="registros">records</span></span>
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
            <tr>
              <th scope="row">NV-88412</th><td>2026-12-21 23:48</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9914)</td>
            </tr>
            <tr>
              <th scope="row">NV-88413</th><td>2026-12-21 23:54</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-warning">HOLD_CUSTOMS</span></td><td>Missing seal XML (see INC-4819)</td>
            </tr>
            <tr>
              <th scope="row">NV-88414</th><td>2026-12-22 00:03</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-info">PROCESSING</span></td><td>Staging batch 88414</td>
            </tr>
            <tr>
              <th scope="row">NV-88415</th><td>2026-12-22 00:11</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9915)</td>
            </tr>
            <tr>
              <th scope="row">NV-88416</th><td>2026-12-22 00:18</td><td>Laredo-Yard4</td><td>H. Morales</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-danger">ERR_TIMEOUT</span></td><td>NVLegacyAPI Scale4 timeout (retry 2/3)</td>
            </tr>
            <tr>
              <th scope="row">NV-88401</th><td>2021-09-14 11:02</td><td>Meridian-Old1</td><td>svc_nvlegacy_ro</td><td>LEGACY_IMPORT</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Frozen Meridian 2021 cutover record</td>
            </tr>
            <tr>
              <th scope="row">NV-88417</th><td>2026-12-22 00:24</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Synced via NVDeploy rev 2026.12b</td>
            </tr>
            <tr>
              <th scope="row">NV-88418</th><td>2026-12-22 00:29</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-warning">PENDING_STAMP</span></td><td>Awaiting supervisor XSL validator</td>
            </tr>
            <tr>
              <th scope="row">NV-88419</th><td>2026-12-22 00:33</td><td>Houston-East</td><td>M. Delgado</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9916)</td>
            </tr>
            <tr>
              <th scope="row">NV-88420</th><td>2026-12-22 00:37</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-warning">HOLD_CUSTOMS</span></td><td>Pedimento mismatch - ping Rocio</td>
            </tr>
            <tr>
              <th scope="row">NV-88411</th><td>2026-12-21 23:31</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9913)</td>
            </tr>
            <tr>
              <th scope="row">NV-88410</th><td>2026-12-21 23:00</td><td>Houston-East</td><td>M. Delgado</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9912)</td>
            </tr>
            <tr>
              <th scope="row">NV-88409</th><td>2026-12-21 22:37</td><td>Laredo-Yard4</td><td>H. Morales</td><td>CHEM_BOND</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88408</th><td>2026-12-21 22:26</td><td>Houston-East</td><td>M. Delgado</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9911)</td>
            </tr>
            <tr>
              <th scope="row">NV-88407</th><td>2026-12-21 21:54</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9910)</td>
            </tr>
            <tr>
              <th scope="row">NV-88406</th><td>2026-12-21 21:20</td><td>Laredo-Yard4</td><td>H. Morales</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9909)</td>
            </tr>
            <tr>
              <th scope="row">NV-88405</th><td>2026-12-21 20:50</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9908)</td>
            </tr>
            <tr>
              <th scope="row">NV-88404</th><td>2026-12-21 20:32</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9907)</td>
            </tr>
            <tr>
              <th scope="row">NV-88403</th><td>2026-12-21 20:16</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9906)</td>
            </tr>
            <tr>
              <th scope="row">NV-88402</th><td>2026-12-21 19:40</td><td>Laredo-Yard4</td><td>H. Morales</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9905)</td>
            </tr>
            <tr>
              <th scope="row">NV-88400</th><td>2026-12-21 19:15</td><td>Laredo-Yard4</td><td>H. Morales</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9904)</td>
            </tr>
            <tr>
              <th scope="row">NV-88399</th><td>2026-12-21 18:50</td><td>Laredo-Yard4</td><td>H. Morales</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9903)</td>
            </tr>
            <tr>
              <th scope="row">NV-88398</th><td>2026-12-21 18:10</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9902)</td>
            </tr>
            <tr>
              <th scope="row">NV-88397</th><td>2026-12-21 17:32</td><td>Houston-East</td><td>M. Delgado</td><td>HAZMAT_CL3</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88396</th><td>2026-12-21 17:17</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9901)</td>
            </tr>
            <tr>
              <th scope="row">NV-88395</th><td>2026-12-21 17:02</td><td>Houston-East</td><td>M. Delgado</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9900)</td>
            </tr>
            <tr>
              <th scope="row">NV-88394</th><td>2026-12-21 16:47</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9899)</td>
            </tr>
            <tr>
              <th scope="row">NV-88393</th><td>2026-12-21 16:12</td><td>Laredo-Yard4</td><td>H. Morales</td><td>HAZMAT_CL3</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88392</th><td>2026-12-21 15:43</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9898)</td>
            </tr>
            <tr>
              <th scope="row">NV-88391</th><td>2026-12-21 15:29</td><td>Laredo-Yard4</td><td>H. Morales</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9897)</td>
            </tr>
            <tr>
              <th scope="row">NV-88390</th><td>2026-12-21 15:16</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9896)</td>
            </tr>
            <tr>
              <th scope="row">NV-88389</th><td>2026-12-21 14:45</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9895)</td>
            </tr>
            <tr>
              <th scope="row">NV-88388</th><td>2026-12-21 14:04</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9894)</td>
            </tr>
            <tr>
              <th scope="row">NV-88387</th><td>2026-12-21 13:29</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9893)</td>
            </tr>
            <tr>
              <th scope="row">NV-88386</th><td>2026-12-21 12:56</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9892)</td>
            </tr>
            <tr>
              <th scope="row">NV-88385</th><td>2026-12-21 12:30</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9891)</td>
            </tr>
            <tr>
              <th scope="row">NV-88384</th><td>2026-12-21 11:54</td><td>Laredo-Yard4</td><td>H. Morales</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9890)</td>
            </tr>
            <tr>
              <th scope="row">NV-88383</th><td>2026-12-21 11:40</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9889)</td>
            </tr>
            <tr>
              <th scope="row">NV-88382</th><td>2026-12-21 11:31</td><td>Houston-East</td><td>M. Delgado</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9888)</td>
            </tr>
            <tr>
              <th scope="row">NV-88381</th><td>2026-12-21 11:22</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9887)</td>
            </tr>
            <tr>
              <th scope="row">NV-88380</th><td>2026-12-21 10:56</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9886)</td>
            </tr>
            <tr>
              <th scope="row">NV-88379</th><td>2026-12-21 10:25</td><td>Houston-East</td><td>M. Delgado</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9885)</td>
            </tr>
            <tr>
              <th scope="row">NV-88378</th><td>2026-12-21 09:45</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9884)</td>
            </tr>
            <tr>
              <th scope="row">NV-88377</th><td>2026-12-21 09:11</td><td>Houston-East</td><td>M. Delgado</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9883)</td>
            </tr>
            <tr>
              <th scope="row">NV-88376</th><td>2026-12-21 08:56</td><td>Houston-East</td><td>M. Delgado</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9882)</td>
            </tr>
            <tr>
              <th scope="row">NV-88375</th><td>2026-12-21 08:21</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9881)</td>
            </tr>
            <tr>
              <th scope="row">NV-88374</th><td>2026-12-21 07:46</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9880)</td>
            </tr>
            <tr>
              <th scope="row">NV-88373</th><td>2026-12-21 07:25</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88372</th><td>2026-12-21 07:04</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>BONDED_COLD</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88371</th><td>2026-12-21 06:33</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9879)</td>
            </tr>
            <tr>
              <th scope="row">NV-88370</th><td>2026-12-21 06:13</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>DRY_FREIGHT</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88369</th><td>2026-12-21 06:00</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9878)</td>
            </tr>
            <tr>
              <th scope="row">NV-88368</th><td>2026-12-21 05:51</td><td>Laredo-Yard4</td><td>H. Morales</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9877)</td>
            </tr>
            <tr>
              <th scope="row">NV-88367</th><td>2026-12-21 05:38</td><td>Laredo-Yard4</td><td>H. Morales</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9876)</td>
            </tr>
            <tr>
              <th scope="row">NV-88366</th><td>2026-12-21 05:05</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9875)</td>
            </tr>
            <tr>
              <th scope="row">NV-88365</th><td>2026-12-21 04:49</td><td>Houston-East</td><td>M. Delgado</td><td>HAZMAT_CL3</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88364</th><td>2026-12-21 04:31</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9874)</td>
            </tr>
            <tr>
              <th scope="row">NV-88363</th><td>2026-12-21 03:54</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9873)</td>
            </tr>
            <tr>
              <th scope="row">NV-88362</th><td>2026-12-21 03:30</td><td>Houston-East</td><td>M. Delgado</td><td>CHEM_BOND</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88361</th><td>2026-12-21 02:55</td><td>Laredo-Yard4</td><td>H. Morales</td><td>CHEM_BOND</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88360</th><td>2026-12-21 02:42</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>CHEM_BOND</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
            <tr>
              <th scope="row">NV-88359</th><td>2026-12-21 02:31</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9872)</td>
            </tr>
            <tr>
              <th scope="row">NV-88358</th><td>2026-12-21 01:57</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9871)</td>
            </tr>
            <tr>
              <th scope="row">NV-88357</th><td>2026-12-21 01:30</td><td>Houston-East</td><td>M. Delgado</td><td>HAZMAT_CL3</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9870)</td>
            </tr>
            <tr>
              <th scope="row">NV-88356</th><td>2026-12-21 00:54</td><td>Houston-East</td><td>M. Delgado</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9869)</td>
            </tr>
            <tr>
              <th scope="row">NV-88355</th><td>2026-12-21 00:30</td><td>Houston-East</td><td>M. Delgado</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9868)</td>
            </tr>
            <tr>
              <th scope="row">NV-88354</th><td>2026-12-21 00:07</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>BONDED_COLD</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9867)</td>
            </tr>
            <tr>
              <th scope="row">NV-88353</th><td>2026-12-20 23:56</td><td>Houston-East</td><td>M. Delgado</td><td>AUTOPARTS_MX</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9866)</td>
            </tr>
            <tr>
              <th scope="row">NV-88352</th><td>2026-12-20 23:45</td><td>Laredo-Yard4</td><td>H. Morales</td><td>DRY_FREIGHT</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9865)</td>
            </tr>
            <tr>
              <th scope="row">NV-88351</th><td>2026-12-20 23:30</td><td>Tacoma-Pier2</td><td>J. Lindqvist</td><td>CHEM_BOND</td>
              <td><span class="label label-success">CLEARED</span></td><td>Archived -&gt; SRV02 (Cat #9864)</td>
            </tr>
            <tr>
              <th scope="row">NV-88350</th><td>2026-12-20 23:18</td><td>Houston-East</td><td>M. Delgado</td><td>BONDED_COLD</td>
              <td><span class="label label-archive">ARCHIVED_RO</span></td><td>Closed shift record, read-only</td>
            </tr>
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
            <label for="batch" data-es="Lote de manifiestos (referencia)">Manifest Batch ID (reference)</label>
            <select id="batch"></select>
            <p id="batch-details" aria-live="polite"></p>
            <form method="post" enctype="multipart/form-data">
              <label for="attachment" data-es="Transformación o adjunto del agente">Broker Transform / Attachment</label>
              <input type="file" name="f" id="attachment" />
              <button type="submit" class="btn" data-es="Enviar paquete a validación">Stage Package for Validation</button>
            </form>
          </div>
        </div>
        <figure>
          <figcaption data-es="Último sello validado">Last Validated Rubber Stamp</figcaption>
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
        <p><strong data-es="Informe de turno">Shift snapshot</strong> &middot; 2026-12-22 00:35:01 UTC</p>
        <p><span data-es="Tarea programada">Scheduled task</span> &middot; <strong>NVLogRotate</strong> <span class="label label-success">OK</span></p>
        <pre>[2026-12-22 00:35:01Z] Rotated 14 PdfSharp temp handles
[2026-12-22 00:35:01Z] NVLogRotate completed</pre>
      </div>
    </section>
  </main>
  <footer>NVDocuStream 2.4.11-hotfix3 (Build 20241009.2) &nbsp;|&nbsp; NorthVane Logistics &amp; Bonded Custody &nbsp;|&nbsp; <span data-es="Uso interno">Internal use</span></footer>
</body>
</html>
