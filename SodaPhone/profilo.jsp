<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.security.*,java.util.*" %>
<%
    // 1. CONTROLLO SESSIONE
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) { 
        response.sendRedirect("index.jsp"); 
        return; 
    }

    String nome = "", cognome = "", emailAttuale = "", temaSalvato = "light", linguaSalvata = "it";
    int permessiUtente = 0; 
    String messaggio = "";
    List<Map<String, String>> accessi = new ArrayList<>();
    String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";

    try (Connection conn = DriverManager.getConnection(dbUrl, "root", "")) {
        
        // --- A. LOGICA DI AGGIORNAMENTO ---
        if ("update".equals(request.getParameter("action"))) {
            String nuovoNome = request.getParameter("nome");
            String nuovoCognome = request.getParameter("cognome");
            String nuovaMail = request.getParameter("email");
            String nuovaPass = request.getParameter("password");
            String nuovoTema = request.getParameter("tema_nascosto");
            String nuovaLingua = request.getParameter("lingua");

            StringBuilder sqlBuilder = new StringBuilder("UPDATE utenti SET tema=?, lingua=?");
            if (nuovoNome != null) sqlBuilder.append(", nome=?");
            if (nuovoCognome != null) sqlBuilder.append(", cognome=?");
            if (nuovaMail != null) sqlBuilder.append(", email=?");
            
            boolean updatePass = (nuovaPass != null && !nuovaPass.isEmpty());
            if (updatePass) sqlBuilder.append(", password_hash=?"); 
            sqlBuilder.append(" WHERE email=?");

            try (PreparedStatement psU = conn.prepareStatement(sqlBuilder.toString())) {
                int p = 1;
                psU.setString(p++, nuovoTema);
                psU.setString(p++, nuovaLingua);
                if (nuovoNome != null) psU.setString(p++, nuovoNome);
                if (nuovoCognome != null) psU.setString(p++, nuovoCognome);
                if (nuovaMail != null) psU.setString(p++, nuovaMail);
                
                if (updatePass) {
                    MessageDigest md = MessageDigest.getInstance("SHA-256");
                    byte[] hash = md.digest(nuovaPass.getBytes("UTF-8"));
                    StringBuilder sb = new StringBuilder();
                    for (byte b : hash) sb.append(String.format("%02x", b));
                    psU.setString(p++, sb.toString());
                }
                psU.setString(p, userEmail);
                psU.executeUpdate();
                
                if (nuovaMail != null && !nuovaMail.equals(userEmail)) {
                    session.setAttribute("userEmail", nuovaMail);
                    userEmail = nuovaMail;
                }
                messaggio = "Profilo aggiornato con successo!";
            }
        }

        // --- B. LOGICA ELIMINAZIONE ACCOUNT ---
        if ("delete".equals(request.getParameter("action"))) {
            try (PreparedStatement ps = conn.prepareStatement("DELETE FROM utenti WHERE email=?")) {
                ps.setString(1, userEmail);
                ps.executeUpdate();
                session.invalidate();
                response.sendRedirect("index.jsp?msg=account_eliminato");
                return;
            }
        }

        // --- C. RECUPERO DATI AGGIORNATI ---
        try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM utenti WHERE email=?")) {
            ps.setString(1, userEmail);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                nome = rs.getString("nome");
                cognome = rs.getString("cognome");
                emailAttuale = rs.getString("email");
                temaSalvato = (rs.getString("tema") != null) ? rs.getString("tema") : "light";
                linguaSalvata = (rs.getString("lingua") != null) ? rs.getString("lingua") : "it";
                permessiUtente = rs.getInt("permessi"); 
            }
        }

        // --- D. CRONOLOGIA ACCESSI ---
        try (PreparedStatement psAcc = conn.prepareStatement(
            "SELECT data_accesso, user_agent FROM cronologia_accessi WHERE email=? ORDER BY data_accesso DESC LIMIT 5")) {
            psAcc.setString(1, userEmail);
            ResultSet rsAcc = psAcc.executeQuery();
            while(rsAcc.next()) {
                Map<String, String> a = new HashMap<>();
                a.put("data", rsAcc.getString("data_accesso"));
                String ua = rsAcc.getString("user_agent");
                String browser = "Altro";
                if (ua != null) {
                    if (ua.contains("Edg")) browser = "Edge";
                    else if (ua.contains("Chrome")) browser = "Chrome";
                    else if (ua.contains("Firefox")) browser = "Firefox";
                    else if (ua.contains("Safari")) browser = "Safari";
                }
                a.put("browser", browser);
                a.put("device", (ua != null && ua.contains("Mobi")) ? "Mobile" : "Desktop");
                accessi.add(a);
            }
        }
    } catch (Exception e) { e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - Profilo Utente</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        :root { --bg: #f8fafc; --card: #ffffff; --text: #1e293b; --text-light: #64748b; --primary: #3a7bd5; --primary-soft: rgba(58, 123, 213, 0.1); --danger: #ff4757; --danger-soft: rgba(255, 71, 87, 0.1); --border: #e2e8f0; --shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1); --admin: #f59e0b; }
        [data-theme="dark"] { --bg: #0f172a; --card: #1e293b; --text: #f8fafc; --text-light: #94a3b8; --border: #334155; }
        body { background: var(--bg); color: var(--text); font-family: 'Inter', sans-serif; transition: background 0.3s; margin: 0; display: flex; min-height: 100vh; }
        nav { width: 280px; background: var(--card); padding: 40px 20px; border-right: 1px solid var(--border); position: fixed; height: 100vh; display: flex; flex-direction: column; box-sizing: border-box; z-index: 100; }
        .nav-links { list-style: none; padding: 0; margin: 0; flex-grow: 1; }
        .nav-links a, .nav-item-static { text-decoration: none; color: var(--text-light); display: flex; align-items: center; gap: 12px; padding: 12px 15px; border-radius: 12px; font-weight: 500; transition: all 0.2s; cursor: pointer; }
        .nav-links a:hover { background: var(--bg); color: var(--primary); }
        .nav-links a.active { background: var(--primary-soft); color: var(--primary); }
        
        .admin-link { background: rgba(245, 158, 11, 0.1) !important; color: var(--admin) !important; border: 1px solid rgba(245, 158, 11, 0.2); }
        .admin-link:hover { background: rgba(245, 158, 11, 0.2) !important; }

        .section-title { font-size: 0.7rem; font-weight: 800; color: var(--text-light); text-transform: uppercase; letter-spacing: 1.2px; margin: 25px 0 10px 15px; opacity: 0.6; }
        .logo { font-size: 1.5rem; font-weight: 800; color: #3a7bd5; text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        main { margin-left: 280px; padding: 40px; width: 100%; max-width: 1000px; box-sizing: border-box; }
        .card { background: var(--card); padding: 30px; border-radius: 24px; border: 1px solid var(--border); margin-bottom: 30px; box-shadow: var(--shadow); }
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        .form-group { margin-bottom: 20px; }
        label { display: block; margin-bottom: 8px; font-weight: 600; font-size: 0.9rem; color: var(--text-light); }
        input, .lang-select { width: 100%; padding: 12px; border-radius: 12px; border: 1px solid var(--border); background: var(--bg); color: var(--text); font-size: 1rem; box-sizing: border-box; }
        .btn { padding: 14px 24px; border-radius: 12px; cursor: pointer; border: none; font-weight: 700; transition: 0.3s; width: 100%; }
        .btn-save { background: var(--primary); color: white; }
        .btn-danger { background: transparent; color: var(--danger); border: 1px solid var(--danger); margin-top: 10px; }
        .theme-switch { position: relative; display: inline-block; width: 40px; height: 20px; }
        .theme-switch input { opacity: 0; width: 0; height: 0; }
        .slider { position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0; background-color: #ccc; transition: .4s; border-radius: 20px; }
        .slider:before { position: absolute; content: ""; height: 14px; width: 14px; left: 3px; bottom: 3px; background-color: white; transition: .4s; border-radius: 50%; }
        input:checked + .slider { background-color: #3a7bd5; }
        input:checked + .slider:before { transform: translateX(20px); }
        table { width: 100%; border-collapse: collapse; }
        th { text-align: left; color: var(--text-light); font-size: 0.75rem; text-transform: uppercase; padding: 12px; border-bottom: 2px solid var(--border); }
        td { padding: 16px 12px; border-bottom: 1px solid var(--border); }

        .goog-te-banner-frame.skiptranslate, .goog-te-gadget-icon { display: none !important; }
        body { top: 0 !important; }
    </style>
</head>
<body data-theme="<%= temaSalvato %>">

<nav>
    <a href="home.jsp" class="logo">🥤 <span>SodaPhone</span></a>
    <ul class="nav-links">
        <li><a href="home.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
        <li><a href="offerte.jsp"><i class="fas fa-bolt"></i> Offerte</a></li>
        <li><a href="movimenti.jsp"><i class="fas fa-history"></i> Movimenti</a></li>
        <li><a href="profilo.jsp" class="active"><i class="fas fa-user"></i> Profilo</a></li>
        
        <% if (permessiUtente == 1) { %>
            <div class="section-title" style="color: var(--admin); opacity: 1;">Amministrazione</div>
            <li>
                <a href="operatore.jsp" class="admin-link">
                    <i class="fas fa-user-shield"></i> Pannello Operatore
                </a>
            </li>
        <% } %>

        <div class="section-title">Preferenze</div>
        <li class="nav-item-static" style="flex-direction: column; align-items: flex-start;">
            <div style="display:flex; align-items:center; gap:12px; margin-bottom:8px;">
                <i class="fas fa-language"></i> Lingua
            </div>
            <select id="sidebarLanguageSelector" class="lang-select" onchange="syncAndSaveLang(this.value)">
                <option value="it" <%= "it".equals(linguaSalvata) ? "selected" : "" %>>Italiano</option>
                <option value="en" <%= "en".equals(linguaSalvata) ? "selected" : "" %>>English</option>
                <option value="fr" <%= "fr".equals(linguaSalvata) ? "selected" : "" %>>Français</option>
                <option value="es" <%= "es".equals(linguaSalvata) ? "selected" : "" %>>Español</option>
                <option value="de" <%= "de".equals(linguaSalvata) ? "selected" : "" %>>Deutsch</option>
            </select>
        </li>

        <div class="section-title">Aspetto</div>
        <li class="nav-item-static">
            <div style="display:flex; align-items:center; justify-content:space-between; width:100%;">
                <div style="display:flex; align-items:center; gap:12px;">
                    <i class="fas fa-moon"></i> Notte
                </div>
                <label class="theme-switch">
                    <input type="checkbox" id="themeToggle" onchange="syncAndSaveTheme(this.checked)" <%= "dark".equals(temaSalvato) ? "checked" : "" %>>
                    <span class="slider"></span>
                </label>
            </div>
        </li>
        
        <li style="margin-top: 20px;"><a href="index.jsp" style="color: var(--danger);"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
    </ul>
</nav>

<main>
    <header>
        <h1>Il mio Profilo</h1>
        <p style="color: var(--text-light)">Le tue impostazioni vengono salvate automaticamente.</p>
    </header>

    <% if(!messaggio.isEmpty()){ %> 
        <div id="statusMsg" style="background: #dcfce7; color: #166534; padding: 15px; border-radius: 10px; margin-bottom: 20px; border: 1px solid #bbf7d0;">
            <%= messaggio %>
        </div> 
    <% } %>

    <div class="card">
        <form id="mainProfileForm" method="POST">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="tema_nascosto" id="tema_nascosto" value="<%= temaSalvato %>">
            
            <div class="form-grid">
                <div class="form-group"><label>Nome</label><input type="text" name="nome" value="<%= nome %>" required></div>
                <div class="form-group"><label>Cognome</label><input type="text" name="cognome" value="<%= cognome %>" required></div>
            </div>
            <div class="form-group"><label>Email</label><input type="email" name="email" value="<%= emailAttuale %>" required></div>
            
            <div class="form-group">
                <label>Lingua Profilo</label>
                <select name="lingua" id="mainLanguageSelector" class="lang-select" onchange="syncAndSaveLang(this.value)">
                    <option value="it" <%= "it".equals(linguaSalvata) ? "selected" : "" %>>Italiano</option>
                    <option value="en" <%= "en".equals(linguaSalvata) ? "selected" : "" %>>English</option>
                    <option value="fr" <%= "fr".equals(linguaSalvata) ? "selected" : "" %>>Français</option>
                    <option value="es" <%= "es".equals(linguaSalvata) ? "selected" : "" %>>Español</option>
                    <option value="de" <%= "de".equals(linguaSalvata) ? "selected" : "" %>>Deutsch</option>
                </select>
            </div>

            <div class="form-group"><label>Nuova Password</label><input type="password" name="password" placeholder="Lascia vuoto per non modificare"></div>
            <button type="submit" class="btn btn-save">Aggiorna Profilo</button>
        </form>
    </div>

    <div class="card">
        <h3><i class="fas fa-shield-alt"></i> Sicurezza Account</h3>
        <table style="margin-top: 15px;">
            <thead><tr><th>Data</th><th>Browser</th><th>Device</th></tr></thead>
            <tbody>
                <% if(accessi.isEmpty()) { %>
                    <tr><td colspan="3" style="text-align:center; color:var(--text-light);">Nessun accesso registrato.</td></tr>
                <% } else {
                    for(Map<String, String> acc : accessi) { %>
                    <tr>
                        <td><%= acc.get("data") %></td>
                        <td><%= acc.get("browser") %></td>
                        <td><%= acc.get("device") %></td>
                    </tr>
                <% } } %>
            </tbody>
        </table>
    </div>

    <form method="POST" onsubmit="return confirm('Sei sicuro? Questa azione è irreversibile.');">
        <input type="hidden" name="action" value="delete">
        <button type="submit" class="btn btn-danger">Elimina Account</button>
    </form>
</main>

<div id="google_translate_element" style="display:none;"></div>

<script type="text/javascript">
    function googleTranslateElementInit() {
        new google.translate.TranslateElement({
            pageLanguage: 'it',
            includedLanguages: 'en,fr,es,de,it',
            autoDisplay: false
        }, 'google_translate_element');
    }
</script>
<script type="text/javascript" src="//translate.google.com/translate_a/element.js?cb=googleTranslateElementInit"></script>

<script>
function syncAndSaveTheme(isDark) {
    const theme = isDark ? 'dark' : 'light';
    document.body.setAttribute('data-theme', theme);
    document.getElementById('tema_nascosto').value = theme;
    document.getElementById('mainProfileForm').submit();
}

function syncAndSaveLang(lang) {
    const cookieVal = "/it/" + lang;
    document.cookie = "googtrans=" + cookieVal + "; path=/";
    document.cookie = "googtrans=" + cookieVal + "; path=/; domain=" + window.location.hostname;
    document.getElementById('mainProfileForm').submit();
}

window.addEventListener('load', () => {
    const linguaDaDB = "<%= linguaSalvata %>";
    if (linguaDaDB !== 'it') {
        const checkCookie = document.cookie.split('; ').find(row => row.startsWith('googtrans='));
        if (!checkCookie || !checkCookie.includes(linguaDaDB)) {
            document.cookie = "googtrans=/it/" + linguaDaDB + "; path=/";
            location.reload(); 
        }
    }
    setTimeout(() => {
        const msg = document.getElementById('statusMsg');
        if(msg) msg.style.display = 'none';
    }, 3000);
});
</script>
</body>
</html>