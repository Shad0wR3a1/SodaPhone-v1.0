<%@ page import="java.sql.*,java.net.*,java.io.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - Accedi alla tua area rinfrescante</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #00d2ff;
            --secondary: #3a7bd5;
            --accent: #ff6b6b;
            --bg: #f0f4f8;
            --card-bg: #ffffff;
            --text-dark: #2d3436;
            --text-light: #636e72;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: 'Inter', 'Segoe UI', system-ui, sans-serif;
        }

        body {
            background: linear-gradient(135deg, #f0f4f8 0%, #e2ebf0 100%);
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-dark);
            overflow: hidden;
            position: relative;
        }

        /* --- BACKGROUND DECORATION --- */
        .bubble {
            position: absolute;
            background: linear-gradient(var(--primary), var(--secondary));
            border-radius: 50%;
            opacity: 0.1;
            z-index: 0;
        }

        /* --- LOGIN CARD --- */
        .login-container {
            background: var(--card-bg);
            width: 90%;
            max-width: 420px;
            padding: 40px;
            border-radius: 30px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.05);
            position: relative;
            z-index: 1;
            text-align: center;
        }

        .logo {
            font-size: 2rem;
            font-weight: 800;
            color: var(--secondary);
            text-decoration: none;
            display: block;
            margin-bottom: 10px;
        }

        .logo span { color: var(--primary); }

        .subtitle {
            color: var(--text-light);
            font-size: 0.95rem;
            margin-bottom: 35px;
        }

        /* --- FORM STYLES --- */
        .form-group {
            text-align: left;
            margin-bottom: 20px;
            position: relative;
        }

        .form-group label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            margin-bottom: 8px;
            margin-left: 5px;
            color: var(--text-dark);
        }

        .input-wrapper {
            position: relative;
        }

        .input-wrapper i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--primary);
            font-size: 1rem;
        }

        input {
            width: 100%;
            padding: 14px 15px 14px 45px;
            border: 2px solid #edf2f7;
            border-radius: 15px;
            font-size: 1rem;
            transition: 0.3s;
            outline: none;
        }

        input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(0, 210, 255, 0.1);
        }

        .forgot-pass {
            display: block;
            text-align: right;
            font-size: 0.8rem;
            color: var(--secondary);
            text-decoration: none;
            margin-top: 5px;
            font-weight: 500;
        }

        /* --- BUTTONS --- */
        .btn-login {
            width: 100%;
            background: linear-gradient(135deg, var(--secondary), var(--primary));
            color: white;
            border: none;
            padding: 16px;
            border-radius: 15px;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            margin-top: 20px;
            transition: transform 0.2s, box-shadow 0.2s;
            box-shadow: 0 10px 20px rgba(58, 123, 213, 0.2);
        }

        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 15px 25px rgba(58, 123, 213, 0.3);
        }

        /* --- SOCIAL LOGIN --- */
        .social-login {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 25px;
            align-items: center;
        }

        .social-btn {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            border: 1px solid #edf2f7;
            background: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: 0.3s;
            color: var(--text-light);
        }

        .social-btn:hover {
            background: #f8fafc;
            border-color: var(--primary);
            color: var(--primary);
        }

        /* --- FOOTER --- */
        .login-footer {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #f0f0f0;
            font-size: 0.9rem;
            color: var(--text-light);
        }

        .login-footer a {
            color: var(--secondary);
            text-decoration: none;
            font-weight: 700;
        }
    </style>
</head>
<body>

    <div class="bubble" style="width: 300px; height: 300px; top: -100px; left: -100px;"></div>
    <div class="bubble" style="width: 200px; height: 200px; bottom: -50px; right: -50px; opacity: 0.05;"></div>

    <div class="login-container">
        <a href="#" class="logo">🥤 Soda<span>Phone</span></a>
        <p class="subtitle">Accedi per gestire la tua linea frizzante</p>

        <form method="POST" action="checkLogin.jsp">
            <div class="form-group">
                <label>Numero di Telefono o Email</label>
                <div class="input-wrapper">
                    <i class="fas fa-user"></i>
                    <input type="text" name="username" placeholder="Es. 333 123 4567" required>
                </div>
            </div>

            <div class="form-group">
                <label>Password</label>
                <div class="input-wrapper">
                    <i class="fas fa-lock"></i>
                    <input type="password" name="password" placeholder="••••••••" required>
                </div>
                <a href="reset_password.jsp" class="forgot-pass">Password dimenticata?</a>
            </div>

            <button type="submit" class="btn-login">Entra in SodaPhone</button>
        </form>

        <div class="login-footer">
            Non hai ancora una SIM? <br>
            <a href="register.jsp">Registrati ora</a>
        </div>
        </div>
    </div>

    <script>
        /**
         * Gestisce l'apertura dei popup per i vari social
         * @param {string} type - 'google', 'facebook' o 'apple'
         */
        function openSocialSim(type) {
            let url = '';
            let w = 500;
            let h = 600;

            // Configurazione specifica per ogni social
            switch(type) {
                case 'google':
                    url = 'google_sim.jsp';
                    w = 500; h = 600;
                    break;
                case 'facebook':
                    url = 'facebook_sim.jsp';
                    w = 580; h = 550;
                    break;
                case 'apple':
                    url = 'apple_sim.jsp';
                    w = 650; h = 700;
                    break;
            }

            // Calcolo posizione centrale (Corretto per gestire multi-monitor)
            const left = (window.screen.width / 2) - (w / 2);
            const top = (window.screen.height / 2) - (h / 2);
            
            // Parametri finestra (senza spazi tra le virgole)
            const features = `width=${w},height=${h},top=${top},left=${left},scrollbars=no,resizable=no`;
            
            const popup = window.open(url, type + 'LoginPopup', features);
            
            if (popup) {
                popup.focus();
            } else {
                alert("Il blocco popup del browser è attivo. Abilitalo per continuare con " + type);
            }
        }
    </script>

</body>
</html>