<%-- 
    stile.jsp: Frammento centralizzato per Tema e Lingua
--%>
<%
    // Recuperiamo i dati dalla sessione o dalle variabili già caricate nella pagina ospite
    String temaPagine = (String) session.getAttribute("temaSalvato");
    if (temaPagine == null) temaPagine = "light"; 
    
    String linguaPagine = (String) session.getAttribute("linguaSalvata");
    if (linguaPagine == null) linguaPagine = "it";
%>

<style>
    /* 1. CSS VARIABILI TEMA (Aggiungi qui i tuoi colori) */
    :root { --bg: #f8fafc; --card: #ffffff; --text: #1e293b; --text-light: #64748b; --primary: #3a7bd5; --border: #e2e8f0; }
    [data-theme="dark"] { --bg: #0f172a; --card: #1e293b; --text: #f8fafc; --text-light: #94a3b8; --border: #334155; }

    /* 2. PULIZIA GOOGLE TRANSLATE (Rende tutto invisibile) */
    .goog-te-banner-frame.skiptranslate, .goog-te-gadget-icon { display: none !important; }
    body { top: 0 !important; }
    .goog-tooltip { display: none !important; }
    .goog-tooltip:hover { display: none !important; }
    .goog-text-highlight { background-color: transparent !important; border: none !important; box-shadow: none !important; }
</style>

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
window.addEventListener('load', () => {
    // Applica il tema salvato
    const temaDaApplicare = "<%= temaPagine %>";
    document.body.setAttribute('data-theme', temaDaApplicare);

    // Forza la traduzione di Google
    const linguaDaApplicare = "<%= linguaPagine %>";
    if (linguaDaApplicare !== 'it') {
        const checkCookie = document.cookie.split('; ').find(row => row.startsWith('googtrans='));
        // Se il cookie non c'è o è diverso da quello voluto, lo impostiamo
        if (!checkCookie || !checkCookie.includes(linguaDaApplicare)) {
            const cookieVal = "/it/" + linguaDaApplicare;
            document.cookie = "googtrans=" + cookieVal + "; path=/";
            document.cookie = "googtrans=" + cookieVal + "; path=/; domain=" + window.location.hostname;
            location.reload(); // Ricarica per rendere effettiva la traduzione
        }
    }
});
</script>