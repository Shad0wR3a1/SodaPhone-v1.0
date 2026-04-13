-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Creato il: Apr 14, 2026 alle 00:06
-- Versione del server: 10.4.32-MariaDB
-- Versione PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `sodaphone`
--

-- --------------------------------------------------------

--
-- Struttura della tabella `cronologia_accessi`
--

CREATE TABLE `cronologia_accessi` (
  `id` int(11) NOT NULL,
  `email` varchar(150) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `user_agent` text DEFAULT NULL,
  `data_accesso` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dump dei dati per la tabella `cronologia_accessi`
--

INSERT INTO `cronologia_accessi` (`id`, `email`, `ip_address`, `user_agent`, `data_accesso`) VALUES
(2, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 19:58:19'),
(3, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36 Edg/146.0.0.0', '2026-04-13 20:02:44'),
(4, 'matteo.ongaro.2007@gmail.com', '172.20.10.1', 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Mobile/15E148 Safari/604.1', '2026-04-13 20:04:26'),
(5, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 20:24:41'),
(6, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 20:31:16'),
(7, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 20:45:57'),
(8, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 20:49:18'),
(9, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:04:27'),
(10, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:05:07'),
(11, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:15:59'),
(12, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:30:27'),
(14, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:31:34'),
(15, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:36:41'),
(16, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:50:02'),
(17, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:50:17'),
(18, 'matteo.ongaro.2007@gmail.com', '0:0:0:0:0:0:0:1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:50:26'),
(19, 'matteo.ongaro.2007@gmail.com', '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 21:59:58'),
(20, 'matteo.ongaro.2007@gmail.com', '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 22:03:54'),
(21, 'matteo.ongaro.2007@gmail.com', '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 22:04:09'),
(22, 'sus@gmail.com', '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 22:04:28'),
(23, 'matteo.ongaro.2007@gmail.com', '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', '2026-04-13 22:04:58');

-- --------------------------------------------------------

--
-- Struttura della tabella `offerte`
--

CREATE TABLE `offerte` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `prezzo` decimal(10,2) NOT NULL,
  `giga_inclusi` int(11) NOT NULL,
  `minuti_inclusi` int(11) NOT NULL,
  `sms_inclusi` int(11) NOT NULL,
  `descrizione` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dump dei dati per la tabella `offerte`
--

INSERT INTO `offerte` (`id`, `nome`, `prezzo`, `giga_inclusi`, `minuti_inclusi`, `sms_inclusi`, `descrizione`) VALUES
(1, 'Soda Piccola', 4.99, 10, 100, 50, '10 Giga | 100 Minuti | 50 SMS'),
(2, 'Soda Media', 6.50, 50, 1000, 300, '50 Giga | 1000 Minuti | 300 SMS'),
(3, 'Soda Grande', 7.99, 200, 99999999, 99999999, '200 Giga | Minuti Illimitati | SMS Illimitati'),
(4, 'Cascata di Soda', 12.99, 600, 5000, 1000, '600 Giga | 5000 Minuti | 1000 SMS');

-- --------------------------------------------------------

--
-- Struttura della tabella `offerte_log`
--

CREATE TABLE `offerte_log` (
  `id` int(11) NOT NULL,
  `utente_email` varchar(150) NOT NULL,
  `azione` varchar(100) NOT NULL,
  `stato_precedente` int(11) DEFAULT 0,
  `id_offerta` int(11) DEFAULT NULL,
  `data_modifica` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dump dei dati per la tabella `offerte_log`
--

INSERT INTO `offerte_log` (`id`, `utente_email`, `azione`, `stato_precedente`, `id_offerta`, `data_modifica`) VALUES
(17, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 1, '2026-04-13 19:58:30'),
(18, 'matteo.ongaro.2007@gmail.com', 'Ricarica', 0, NULL, '2026-04-13 19:59:01'),
(19, 'matteo.ongaro.2007@gmail.com', 'Ricarica', 0, NULL, '2026-04-13 19:59:09'),
(20, 'matteo.ongaro.2007@gmail.com', 'Rinnovo Offerte', 0, NULL, '2026-04-13 19:59:12'),
(21, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, NULL, '2026-04-13 21:15:48'),
(22, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 2, '2026-04-13 21:15:49'),
(23, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 1, '2026-04-13 21:15:50'),
(24, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 2, '2026-04-13 21:15:51'),
(25, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, NULL, '2026-04-13 21:15:51'),
(26, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 4, '2026-04-13 21:15:52'),
(27, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 4, '2026-04-13 21:15:53'),
(28, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 3, '2026-04-13 21:28:35'),
(29, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 1, '2026-04-13 21:29:05'),
(30, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 3, '2026-04-13 21:29:07'),
(33, 'matteo.ongaro.2007@gmail.com', 'Rinnovo Offerte', 0, NULL, '2026-04-13 21:50:42'),
(34, 'matteo.ongaro.2007@gmail.com', 'Rinnovo Offerte', 0, NULL, '2026-04-13 22:01:27'),
(35, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 4, '2026-04-13 22:01:31'),
(36, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 3, '2026-04-13 22:01:32'),
(37, 'matteo.ongaro.2007@gmail.com', 'Attivata', 0, 2, '2026-04-13 22:01:33'),
(38, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 3, '2026-04-13 22:01:33'),
(39, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 4, '2026-04-13 22:01:34'),
(40, 'matteo.ongaro.2007@gmail.com', 'Disattivata', 1, 2, '2026-04-13 22:01:34'),
(41, 'sus@gmail.com', 'Attivata', 0, 4, '2026-04-13 22:04:36'),
(42, 'sus@gmail.com', 'Attivata', 0, 2, '2026-04-13 22:04:37'),
(43, 'sus@gmail.com', 'Attivata', 0, 3, '2026-04-13 22:04:37'),
(44, 'sus@gmail.com', 'Disattivata', 1, 4, '2026-04-13 22:04:38'),
(45, 'sus@gmail.com', 'Disattivata', 1, 2, '2026-04-13 22:04:38'),
(46, 'sus@gmail.com', 'Disattivata', 1, 3, '2026-04-13 22:04:39'),
(47, 'sus@gmail.com', 'Ricarica', 0, NULL, '2026-04-13 22:04:44');

-- --------------------------------------------------------

--
-- Struttura della tabella `utenti`
--

CREATE TABLE `utenti` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `cognome` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `telefono` varchar(20) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `tema` varchar(20) DEFAULT 'light',
  `lingua` varchar(5) DEFAULT 'it',
  `credito` decimal(10,2) DEFAULT 0.00,
  `giga_usati` decimal(10,2) DEFAULT 0.00,
  `minuti_usati` decimal(10,2) DEFAULT 0.00,
  `giga_totali` decimal(10,2) DEFAULT 0.00,
  `sms_usati` decimal(10,2) DEFAULT 0.00,
  `sms_totali` decimal(10,2) DEFAULT 0.00,
  `data_registrazione` timestamp NOT NULL DEFAULT current_timestamp(),
  `minuti_totali` decimal(10,2) DEFAULT 0.00,
  `permessi` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dump dei dati per la tabella `utenti`
--

INSERT INTO `utenti` (`id`, `nome`, `cognome`, `email`, `telefono`, `password_hash`, `tema`, `lingua`, `credito`, `giga_usati`, `minuti_usati`, `giga_totali`, `sms_usati`, `sms_totali`, `data_registrazione`, `minuti_totali`, `permessi`) VALUES
(2, 'Matteo Ongaro', 'Ongaro', 'matteo.ongaro.2007@gmail.com', '3483139952', 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', 'dark', 'it', 0.02, 0.00, 0.00, 50.00, 0.00, 100.00, '2026-04-13 19:57:51', 0.00, 1),
(4, 'sus', 'sus', 'sus@gmail.com', '1111111111', 'a76b338874117acd5c4151e0f532cb7bd4d84764d818a52d61acdb44aa7a4a16', 'light', 'it', 10.00, 0.00, 0.00, 50.00, 0.00, 100.00, '2026-04-13 22:04:24', 0.00, 0);

-- --------------------------------------------------------

--
-- Struttura della tabella `utenti_offerte`
--

CREATE TABLE `utenti_offerte` (
  `id` int(11) NOT NULL,
  `email_utente` varchar(150) DEFAULT NULL,
  `id_offerta` int(11) DEFAULT NULL,
  `data_attivazione` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dump dei dati per la tabella `utenti_offerte`
--

INSERT INTO `utenti_offerte` (`id`, `email_utente`, `id_offerta`, `data_attivazione`) VALUES
(12, 'matteo.ongaro.2007@gmail.com', 1, '2026-04-13 21:29:05');

--
-- Indici per le tabelle scaricate
--

--
-- Indici per le tabelle `cronologia_accessi`
--
ALTER TABLE `cronologia_accessi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_email_accesso` (`email`);

--
-- Indici per le tabelle `offerte`
--
ALTER TABLE `offerte`
  ADD PRIMARY KEY (`id`);

--
-- Indici per le tabelle `offerte_log`
--
ALTER TABLE `offerte_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `utente_email` (`utente_email`),
  ADD KEY `id_offerta` (`id_offerta`);

--
-- Indici per le tabelle `utenti`
--
ALTER TABLE `utenti`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `telefono` (`telefono`);

--
-- Indici per le tabelle `utenti_offerte`
--
ALTER TABLE `utenti_offerte`
  ADD PRIMARY KEY (`id`),
  ADD KEY `email_utente` (`email_utente`),
  ADD KEY `id_offerta` (`id_offerta`);

--
-- AUTO_INCREMENT per le tabelle scaricate
--

--
-- AUTO_INCREMENT per la tabella `cronologia_accessi`
--
ALTER TABLE `cronologia_accessi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT per la tabella `offerte`
--
ALTER TABLE `offerte`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT per la tabella `offerte_log`
--
ALTER TABLE `offerte_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=48;

--
-- AUTO_INCREMENT per la tabella `utenti`
--
ALTER TABLE `utenti`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT per la tabella `utenti_offerte`
--
ALTER TABLE `utenti_offerte`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- Limiti per le tabelle scaricate
--

--
-- Limiti per la tabella `cronologia_accessi`
--
ALTER TABLE `cronologia_accessi`
  ADD CONSTRAINT `fk_email_accesso` FOREIGN KEY (`email`) REFERENCES `utenti` (`email`) ON DELETE CASCADE;

--
-- Limiti per la tabella `offerte_log`
--
ALTER TABLE `offerte_log`
  ADD CONSTRAINT `offerte_log_ibfk_1` FOREIGN KEY (`utente_email`) REFERENCES `utenti` (`email`) ON DELETE CASCADE,
  ADD CONSTRAINT `offerte_log_ibfk_2` FOREIGN KEY (`id_offerta`) REFERENCES `offerte` (`id`) ON DELETE SET NULL;

--
-- Limiti per la tabella `utenti_offerte`
--
ALTER TABLE `utenti_offerte`
  ADD CONSTRAINT `utenti_offerte_ibfk_1` FOREIGN KEY (`email_utente`) REFERENCES `utenti` (`email`) ON DELETE CASCADE,
  ADD CONSTRAINT `utenti_offerte_ibfk_2` FOREIGN KEY (`id_offerta`) REFERENCES `offerte` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
