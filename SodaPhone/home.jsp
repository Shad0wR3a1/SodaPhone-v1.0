<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. RECUPERO E VERIFICA SESSIONE
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    userEmail = userEmail.trim();

    // 2. DICHIARAZIONE VARIABILI
    String nome = "Utente"; 
    double credito = 0;
    double gigaUsati = 0;
    double smsUsati = 0;
    double gigaTotali = 0;
    double minutiTotali = 0;
    double smsTotali = 0;
    String messaggioFeedback = null;
    List<Map<String, String>> transazioni = new ArrayList<>();
    List<String> nomiOfferteAttive = new ArrayList<>();

    Connection conn = null;
    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        // --- 3. LOGICA DI RINNOVO (GESTIONE AZIONE POST) ---
        String azione = request.getParameter("azione");
        if ("rinnova_ora".equals(azione)) {
            double costoRinnovo = 0;
            // Calcolo costo totale
            PreparedStatement psCosto = conn.prepareStatement("SELECT SUM(o.prezzo) as tot FROM offerte o JOIN utenti_offerte uo ON o.id = uo.id_offerta WHERE uo.email_utente = ?");
            psCosto.setString(1, userEmail);
            ResultSet rsC = psCosto.executeQuery();
            if (rsC.next()) { costoRinnovo = rsC.getDouble("tot"); }
            rsC.close(); psCosto.close();

            // Recupero credito attuale
            double creditoAttuale = 0;
            PreparedStatement psCred = conn.prepareStatement("SELECT credito FROM utenti WHERE email=?");
            psCred.setString(1, userEmail);
            ResultSet rsCr = psCred.executeQuery();
            if (rsCr.next()) { creditoAttuale = rsCr.getDouble("credito"); }
            rsCr.close(); psCred.close();

            if (costoRinnovo > 0 && creditoAttuale >= costoRinnovo) {
                // Eseguo Update
                PreparedStatement psUpd = conn.prepareStatement("UPDATE utenti SET credito = credito - ?, giga_usati = 0, sms_usati = 0 WHERE email = ?");
                psUpd.setDouble(1, costoRinnovo);
                psUpd.setString(2, userEmail);
                psUpd.executeUpdate();
                psUpd.close();

                // Inserisco Log
                PreparedStatement psLog = conn.prepareStatement("INSERT INTO offerte_log (utente_email, azione, data_modifica) VALUES (?, 'Rinnovo Offerte', NOW())");
                psLog.setString(1, userEmail);
                psLog.executeUpdate();
                psLog.close();
                messaggioFeedback = "SUCCESS: Rinnovo effettuato! €" + String.format("%.2f", costoRinnovo) + " scalati.";
            } else if (costoRinnovo == 0) {
                messaggioFeedback = "INFO: Non hai offerte attive da rinnovare.";
            } else {
                messaggioFeedback = "ERROR: Credito insufficiente. Necessari €" + String.format("%.2f", costoRinnovo);
            }
        }

        // --- 4. CARICAMENTO DATI AGGIORNATI ---
        
        // Totali offerta
        PreparedStatement psTot = conn.prepareStatement("SELECT SUM(o.giga_inclusi) as totG, SUM(o.minuti_inclusi) as totM, SUM(o.sms_inclusi) as totS FROM offerte o JOIN utenti_offerte uo ON o.id = uo.id_offerta WHERE uo.email_utente = ?");
        psTot.setString(1, userEmail);
        ResultSet rsT = psTot.executeQuery();
        if (rsT.next()) {
            gigaTotali = rsT.getDouble("totG");
            minutiTotali = rsT.getDouble("totM");
            smsTotali = rsT.getDouble("totS");
        }
        rsT.close(); psTot.close();

        // --- INFO UTENTE ---
// Qui aggiungiamo il tipo (PreparedStatement e ResultSet) perché evidentemente non erano state dichiarate prima
PreparedStatement psUser = conn.prepareStatement("SELECT nome, credito, giga_usati, sms_usati, tema FROM utenti WHERE email=?");
psUser.setString(1, userEmail);
ResultSet rsU = psUser.executeQuery();

if (rsU.next()) {
    nome = rsU.getString("nome");
    credito = rsU.getDouble("credito");
    gigaUsati = rsU.getDouble("giga_usati");
    smsUsati = rsU.getDouble("sms_usati");
    
    // Sincronizza il tema
    session.setAttribute("temaSalvato", rsU.getString("tema"));
}
rsU.close(); 
psUser.close();

        // Transazioni
        PreparedStatement psAtt = conn.prepareStatement("SELECT l.azione, l.data_modifica, o.nome as nome_offerta FROM offerte_log l LEFT JOIN offerte o ON l.id_offerta = o.id WHERE l.utente_email=? ORDER BY l.data_modifica DESC LIMIT 2");
        psAtt.setString(1, userEmail);
        ResultSet rsA = psAtt.executeQuery();
        while (rsA.next()) {
            Map<String, String> t = new HashMap<>();
            t.put("tipo", rsA.getString("azione"));
            t.put("data", rsA.getString("data_modifica"));
            t.put("titolo", rsA.getString("nome_offerta") != null ? rsA.getString("nome_offerta") : rsA.getString("azione"));
            transazioni.add(t);
        }
        rsA.close(); psAtt.close();

        // Nomi Offerte
        PreparedStatement psNom = conn.prepareStatement("SELECT o.nome FROM offerte o JOIN utenti_offerte uo ON o.id = uo.id_offerta WHERE uo.email_utente=?");
        psNom.setString(1, userEmail);
        ResultSet rsN = psNom.executeQuery();
        while (rsN.next()) { nomiOfferteAttive.add(rsN.getString("nome")); }
        rsN.close(); psNom.close();

    } catch (Exception e) { 
        e.printStackTrace(); 
    } finally { 
        if (conn != null) try { conn.close(); } catch (Exception e) {} 
    }

    // Calcolo percentuali
    double percGiga = gigaTotali > 0 ? Math.max(0, ((gigaTotali - gigaUsati) / gigaTotali) * 100) : 0;
    double percSms = smsTotali > 0 ? Math.max(0, ((smsTotali - smsUsati) / smsTotali) * 100) : 0;
    if (gigaTotali > 9999) percGiga = 100;
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <%@ include file="stile.jsp" %>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #00d2ff; --secondary: #3a7bd5; --success: #2ecc71; --danger: #ff4757; --bg: #f8fafc; --card: #ffffff; --text-dark: #1e293b; --text-light: #64748b; --border: #e2e8f0; --nav-active: #f1f5f9; }
        [data-theme="dark"] { --bg: #0f172a; --card: #1e293b; --text-dark: #f8fafc; --text-light: #94a3b8; --border: #334155; --nav-active: #2d3748; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); display: flex; min-height: 100vh; color: var(--text-dark); transition: 0.3s; }
        nav { width: 260px; background: var(--card); border-right: 1px solid var(--border); padding: 30px 20px; position: fixed; height: 100vh; z-index: 10; }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        .nav-links { list-style: none; }
        .nav-links a { display: flex; align-items: center; padding: 12px 15px; text-decoration: none; color: var(--text-light); border-radius: 12px; margin-bottom: 8px; transition: 0.3s; }
        .nav-links a.active { background: var(--nav-active); color: var(--secondary); font-weight: 600; }
        main { margin-left: 260px; flex-grow: 1; padding: 40px; width: calc(100% - 260px); }
        .dashboard-grid { display: grid; grid-template-columns: 1fr 350px; gap: 30px; }
        .card { background: var(--card); padding: 25px; border-radius: 20px; border: 1px solid var(--border); box-shadow: 0 4px 12px rgba(0,0,0,0.03); margin-bottom: 25px; }
        .credit-banner { background: linear-gradient(135deg, var(--secondary), var(--primary)); color: white; border: none; }
        .credit-banner h2 { font-size: 2.8rem; font-weight: 800; margin: 10px 0; color: white !important; }
        .btn-topup { background: rgba(255,255,255,0.2); border: 1px solid rgba(255,255,255,0.4); color: white; padding: 10px 20px; border-radius: 10px; cursor: pointer; font-weight: 600; transition: 0.3s; }
        .usage-item { margin-bottom: 25px; }
        .usage-info { display: flex; justify-content: space-between; margin-bottom: 8px; font-weight: 600; font-size: 0.9rem; }
        .progress-container { width: 100%; height: 12px; background: var(--border); border-radius: 10px; overflow: hidden; }
        .progress-bar { height: 100%; border-radius: 10px; transition: width 0.5s ease; }
        .feedback-msg { padding: 15px; border-radius: 12px; margin-bottom: 20px; font-weight: 600; font-size: 0.9rem; }
        .modal-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.6); backdrop-filter: blur(6px); display: none; justify-content: center; align-items: center; z-index: 2000; }
        .modal-content { background: var(--card); padding: 40px; border-radius: 28px; width: 100%; max-width: 420px; text-align: center; }
        .loader { border: 4px solid var(--border); border-top: 4px solid var(--secondary); border-radius: 50%; width: 40px; height: 40px; animation: spin 1s linear infinite; margin: 20px auto; }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
    </style>
</head>
<body>

    <nav>
        <a href="home.jsp" class="logo">🥤 <span>SodaPhone</span></a>
        <ul class="nav-links">
            <li><a href="home.jsp" class="active"><i class="fas fa-home"></i> <span>Dashboard</span></a></li>
            <li><a href="offerte.jsp"><i class="fas fa-bolt"></i> <span>Offerte</span></a></li>
            <li><a href="movimenti.jsp"><i class="fas fa-history"></i> <span>Movimenti</span></a></li>
            <li><a href="profilo.jsp"><i class="fas fa-user"></i> <span>Profilo</span></a></li>
            <li style="margin-top: 20px; border-top: 1px solid var(--border); padding-top: 10px;">
                <a href="index.jsp" style="color: var(--danger); font-weight: 600;"><i class="fas fa-sign-out-alt"></i> <span>Logout</span></a>
            </li>
        </ul>
    </nav>

    <main>
        <header style="margin-bottom: 35px;">
            <h1>Ciao, <%= nome %> 👋</h1>
            <p style="color: var(--text-light);">La tua area rinfrescante è pronta.</p>
        </header>

        <% if (messaggioFeedback != null) { 
            boolean isErr = messaggioFeedback.startsWith("ERROR");
            boolean isSucc = messaggioFeedback.startsWith("SUCCESS");
            String bgCol = isErr ? "#fee2e2" : (isSucc ? "#dcfce7" : "#fef9c3");
            String txtCol = isErr ? "#991b1b" : (isSucc ? "#166534" : "#854d0e");
        %>
            <div class="feedback-msg" style="background: <%= bgCol %>; color: <%= txtCol %>;">
                <i class="fas <%= isErr ? "fa-times-circle" : "fa-check-circle" %>"></i>
                <%= messaggioFeedback.substring(messaggioFeedback.indexOf(":") + 1) %>
            </div>
        <% } %>

        <div class="dashboard-grid">
            <div class="main-col">
                <div class="card credit-banner">
                    <p style="text-transform: uppercase; font-size: 0.8rem; font-weight: 700; letter-spacing: 1px; color: white;">Credito Residuo</p>
                    <h2>€ <%= String.format(Locale.ITALY, "%.2f", credito) %></h2>
                    <div style="display: flex; gap: 10px;">
                        <button class="btn-topup" onclick="openModal()"><i class="fas fa-plus"></i> Ricarica</button>
                        <form method="POST" action="home.jsp">
                            <input type="hidden" name="azione" value="rinnova_ora">
                            <button type="submit" class="btn-topup" style="background: white; color: var(--secondary);">
                                <i class="fas fa-sync-alt"></i> Rinnova ora
                            </button>
                        </form>
                    </div>
                </div>

                <div class="card">
                    <div class="card-title" style="font-weight:700; margin-bottom:20px; display: flex; justify-content: space-between; align-items: center;">
                        <span><i class="fas fa-chart-line" style="color: var(--secondary);"></i> I tuoi Consumi</span>
                        <div>
                            <button id="btnSimula" class="btn-simula" style="background: color: white; border: none; padding: 8px 15px; border-radius: 8px; cursor: pointer;" onclick="toggleSimulazione(true)">Simula Consumo</button>
                            <button id="btnStop" style="display:none; background: var(--danger); color: white; border: none; padding: 8px 15px; border-radius: 8px; cursor: pointer;" onclick="toggleSimulazione(false)">Stop</button>
                        </div>
                    </div>
                    
                    <% if (gigaTotali == 0 && minutiTotali == 0) { %>
                        <div style="background: var(--bg); padding: 15px; border-radius: 12px; color: var(--text-light); font-size: 0.9rem; border: 1px solid var(--border);">
                            <i class="fas fa-info-circle"></i> Non hai offerte attive. <a href="offerte.jsp" style="color: var(--secondary); font-weight: 600;">Attivane una!</a>
                        </div>
                    <% } else { %>
                        <div class="usage-item">
                            <div class="usage-info">
                                <span><i class="fas fa-wifi"></i> Traffico Dati</span>
                                <span id="gigaLabel" style="color: var(--secondary);">
                                    <%= gigaTotali > 9999 ? "Illimitati" : String.format("%.1f", (gigaTotali - gigaUsati)) + " / " + gigaTotali + " GB" %>
                                </span>
                            </div>
                            <div class="progress-container">
                                <div id="gigaBar" class="progress-bar" style="width: <%= percGiga %>%; background: var(--secondary);"></div>
                            </div>
                        </div>

                        <div class="usage-item" style="margin-top:20px;">
                            <div class="usage-info">
                                <span><i class="fas fa-phone"></i> Minuti</span>
                                <span style="color: var(--success);">
                                    <%= minutiTotali > 9999 ? "Illimitati" : minutiTotali + " Min" %>
                                </span>
                            </div>
                            <div class="progress-container">
                                <div class="progress-bar" style="width: 100%; background: var(--success);"></div>
                            </div>
                        </div>

                        <div class="usage-item" style="margin-top:20px;">
                            <div class="usage-info">
                                <span><i class="fas fa-comment-alt"></i> SMS</span>
                                <span style="color: #f39c12;">
                                    <%= smsTotali > 9999 ? "Illimitati" : (int)(smsTotali - smsUsati) + " / " + (int)smsTotali %>
                                </span>
                            </div>
                            <div class="progress-container">
                                <div class="progress-bar" style="width: <%= percSms %>%; background: #f39c12;"></div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>

            <div class="side-col">
                <div class="card">
                    <div class="card-title" style="font-weight:700; margin-bottom:15px;">Offerte Attive</div>
                    <% if (nomiOfferteAttive.isEmpty()) { %>
                        <p style="color: var(--text-light); font-size: 0.9rem;">Nessuna promo attiva.</p>
                    <% } else {
                        for (String o : nomiOfferteAttive) { %>
                        <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 12px;">
                            <div style="width: 8px; height: 8px; background: var(--success); border-radius: 50%;"></div>
                            <span style="font-weight: 600; font-size:0.95rem;"><%= o %></span>
                        </div>
                    <% } } %>
                </div>

                <div class="card">
                    <div class="card-title" style="font-weight:700; margin-bottom:15px;">Ultime Attività</div>
                    <% for (Map<String, String> t : transazioni) { 
                        boolean isDis = t.get("tipo").toLowerCase().contains("disattivata") || t.get("tipo").toLowerCase().contains("error");
                        String col = isDis ? "var(--danger)" : "var(--success)";
                    %>
                        <div style="display: flex; justify-content: space-between; align-items: center; padding: 12px; margin-bottom: 8px; background: var(--bg); border-radius: 10px; border-left: 4px solid <%= col %>;">
                            <div>
                                <div style="font-weight: 700; font-size: 0.8rem;"><%= t.get("titolo") %></div>
                                <small style="color: var(--text-light); font-size: 0.7rem;"><%= t.get("data").length() > 16 ? t.get("data").substring(0, 16) : t.get("data") %></small>
                            </div>
                            <div style="font-size: 0.65rem; font-weight: 800; color: <%= col %>; text-transform: uppercase;"><%= t.get("tipo") %></div>
                        </div>
                    <% } %>
                    <a href="movimenti.jsp" style="display: block; text-align: center; font-size: 0.8rem; color: var(--secondary); text-decoration: none; font-weight: 600; margin-top: 10px;">Vedi tutti</a>
                </div>
            </div>
        </div>
    </main>

    <div class="modal-overlay" id="modalRicarica">
        <div class="modal-content">
            <h3>💳 Ricarica Credito</h3>
            <form id="formRicarica" action="Ricarica.jsp" method="POST">
                <select name="amount" style="width:100%; padding:12px; margin:20px 0; border-radius:10px; border: 1px solid var(--border);">
                    <option value="5">€ 5,00</option>
                    <option value="10" selected>€ 10,00</option>
                    <option value="20">€ 20,00</option>
                    <option value="50">€ 50,00</option>
                </select>
                <button type="button" class="btn-topup" style="background:var(--secondary); width:100%; border:none; padding:15px;" onclick="avviaPagamento()">Paga Ora</button>
                <p onclick="closeModal()" style="margin-top:15px; cursor:pointer; color:var(--text-light); font-size: 0.9rem;">Annulla</p>
            </form>
            <div id="loadingArea" style="display:none;">
                <div class="loader"></div>
                <p>Elaborazione pagamento...</p>
            </div>
        </div>
    </div>

    <script>
        function openModal() { document.getElementById('modalRicarica').style.display = 'flex'; }
        function closeModal() { document.getElementById('modalRicarica').style.display = 'none'; }
        function avviaPagamento() {
            document.getElementById('formRicarica').style.display = 'none';
            document.getElementById('loadingArea').style.display = 'block';
            setTimeout(() => { document.getElementById('formRicarica').submit(); }, 2000);
        }

        var simInterval = null;
        var gigaIniziali = <%= (gigaTotali - gigaUsati) %>;
        var gigaCorrenti = gigaIniziali;

        var smsIniziali = <%= smsTotali - smsUsati %>;
        var smsCorrenti = smsIniziali;

        const gigaTot = <%= gigaTotali %>;
        const smsTot = <%= smsTotali %>;

        function toggleSimulazione(attiva) {
            const btnSim = document.getElementById('btnSimula');
            const btnStop = document.getElementById('btnStop');

            if (attiva) {
                btnSim.style.display = 'none';
                btnStop.style.display = 'inline-block';
                simInterval = setInterval(() => {
                    if (gigaCorrenti > 0) {
                        gigaCorrenti -= 0.1;
                        let perc = (gigaCorrenti / gigaTot) * 100;
                        document.getElementById('gigaBar').style.width = perc + "%";
                        document.getElementById('gigaLabel').innerText = gigaCorrenti.toFixed(1) + " / " + gigaTot + " GB";
                    }

                    function toggleSimulazione(attiva) {
    const btnSim = document.getElementById('btnSimula');
    const btnStop = document.getElementById('btnStop');

    if (attiva) {
        btnSim.style.display = 'none';
        btnStop.style.display = 'inline-block';
        simInterval = setInterval(() => {
            // --- GIGA ---
            if (gigaCorrenti > 0) {
                gigaCorrenti -= 0.1;
                var perc = (gigaCorrenti / gigaTot) * 100;
                var gigaBar = document.getElementById('gigaBar');
                if(gigaBar) gigaBar.style.width = perc + "%";
                document.getElementById('gigaLabel').innerText = gigaCorrenti.toFixed(1) + " / " + gigaTot + " GB";
            }

            /*// --- SMS --- Se abilitato non permette la simulazione rendendo inutile il pulsante simula il consumo
            if (smsCorrenti > 0) {
                smsCorrenti -= 1;
                var percSms = (smsCorrenti / smsTot) * 100;
                var smsBar = document.querySelector('.progress-bar[style*="f39c12"]');
                if(smsBar) smsBar.style.width = percSms + "%";
                document.getElementById('smsLabel').innerText = (smsCorrenti > 0 ? smsCorrenti + " / " : "0 / ") + smsTot + " SMS";*/
        }, 1000);
    } else {
        clearInterval(simInterval);
        let consumatoOra = gigaIniziali - gigaCorrenti;
        // Aggiungi qui anche il calcolo per gli SMS se vuoi salvarli nel DB
        if (consumatoOra > 0) {
            fetch('updateGiga.jsp?consumo=' + consumatoOra.toFixed(2))
                .then(() => { location.reload(); });
        }
        btnSim.style.display = 'inline-block';
        btnStop.style.display = 'none';
    }
}

                }, 1000);
            } else {
                clearInterval(simInterval);
                let consumatoOra = gigaIniziali - gigaCorrenti;
                if (consumatoOra > 0) {
                    fetch('updateGiga.jsp?consumo=' + consumatoOra.toFixed(2))
                        .then(() => { location.reload(); });
                }
                btnSim.style.display = 'inline-block';
                btnStop.style.display = 'none';
            }
        }
    </script>
</body>
</html>