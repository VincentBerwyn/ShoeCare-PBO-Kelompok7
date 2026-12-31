<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Halaman gagal dimuat | ShoeCare</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/style.css">
</head>
<body>
<main class="sedang">
  <h1>Halaman gagal dimuat</h1>
  <p>Terjadi gangguan saat membaca data. Silakan coba beberapa saat lagi.</p>
  <br><a class="tombol" href="<%= request.getContextPath() %>/KatalogServlet">Coba lagi</a>
</main>
</body>
</html>
<% application.log("Halaman gagal dimuat", exception); %>
