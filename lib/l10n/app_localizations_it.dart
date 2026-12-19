// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Pocket Sense';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get save => 'Salva';

  @override
  String get edit => 'Modifica';

  @override
  String get retry => 'Riprova';

  @override
  String get tryAgain => 'Prova di nuovo';

  @override
  String get add => 'Aggiungi';

  @override
  String get newItem => 'Nuovo';

  @override
  String get more => 'Altro';

  @override
  String get done => 'Fatto';

  @override
  String whatsNewTitle(String version) {
    return 'Novità della versione $version';
  }

  @override
  String get whatsNewFeatures => 'Nuove funzionalità';

  @override
  String get whatsNewImprovements => 'Miglioramenti';

  @override
  String get whatsNewChanges => 'Modifiche';

  @override
  String get whatsNewFixes => 'Correzioni';

  @override
  String get all => 'Tutti';

  @override
  String get expense => 'Spesa';

  @override
  String get income => 'Entrata';

  @override
  String get category => 'Categoria';

  @override
  String get categoryOptional => 'Categoria (facoltativa)';

  @override
  String get amount => 'Importo';

  @override
  String get date => 'Data';

  @override
  String get description => 'Descrizione';

  @override
  String get descriptionOptional => 'Descrizione (facoltativa)';

  @override
  String get merchant => 'Esercente';

  @override
  String get merchantOptional => 'Esercente (facoltativo)';

  @override
  String get merchantSearchHint => 'Cerca o crea esercenti…';

  @override
  String get notesOptional => 'Note (facoltative)';

  @override
  String get notesHint => 'Altri dettagli…';

  @override
  String get type => 'Tipo';

  @override
  String get uncategorized => 'Senza categoria';

  @override
  String get transactionFallback => 'Transazione';

  @override
  String deleteFailed(String error) {
    return 'Eliminazione non riuscita: $error';
  }

  @override
  String saveFailed(String error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String deleteNamedTitle(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get couldNotLoad => 'Impossibile caricare';

  @override
  String get navHome => 'Home';

  @override
  String get navOverview => 'Panoramica';

  @override
  String get navActivity => 'Attività';

  @override
  String get navBudgets => 'Budget';

  @override
  String get navRecurring => 'Ricorrenti';

  @override
  String get settings => 'Impostazioni';

  @override
  String get startupErrorTitle => 'Impossibile aprire i dati';

  @override
  String keyringUnavailable(String detail) {
    return 'Il portachiavi di sistema non è disponibile ($detail). Pocket Sense vi conserva la chiave di crittografia. Su Linux verifica che un servizio Secret Service, come GNOME Keyring o KWallet, sia in esecuzione e sbloccato.';
  }

  @override
  String keystoreUnavailableAndroid(String detail) {
    return 'Il keystore di Android, che conserva la chiave di crittografia di Pocket Sense, non ha risposto ($detail). Non è stato eliminato nulla. Riprova o riavvia il telefono se il problema persiste.';
  }

  @override
  String get dbKeyLost =>
      'I dati sono crittografati, ma la chiave non è più nel portachiavi di sistema e non è possibile aprirli. Puoi cancellarli e ricominciare.';

  @override
  String get eraseAllTitle => 'Cancellare tutti i dati?';

  @override
  String get eraseAllBody =>
      'Tutto ciò che è memorizzato in Pocket Sense su questo dispositivo verrà eliminato. L’operazione è irreversibile. I dispositivi sincronizzati conserveranno i dati e non si sincronizzeranno più con questo.';

  @override
  String get erase => 'Cancella';

  @override
  String get eraseAndStartOver => 'Cancella e ricomincia';

  @override
  String get catGroceries => 'Spesa alimentare';

  @override
  String get catDining => 'Ristoranti';

  @override
  String get catCoffee => 'Caffè';

  @override
  String get catTransport => 'Trasporti';

  @override
  String get catHousing => 'Abitazione';

  @override
  String get catUtilities => 'Utenze';

  @override
  String get catEntertainment => 'Intrattenimento';

  @override
  String get catShopping => 'Acquisti';

  @override
  String get catHealth => 'Salute';

  @override
  String get catSubscriptions => 'Abbonamenti';

  @override
  String get catOtherExpense => 'Altre spese';

  @override
  String get catSalary => 'Stipendio';

  @override
  String get catFreelance => 'Lavoro autonomo';

  @override
  String get catOtherIncome => 'Altre entrate';

  @override
  String get catLoansPaid => 'Prestiti rimborsati';

  @override
  String get catLoansReceived => 'Prestiti ricevuti';

  @override
  String get statIncomeMonth => 'Entrate (mese)';

  @override
  String get statSpentMonth => 'Spese (mese)';

  @override
  String get statNetMonth => 'Saldo (mese)';

  @override
  String get statYearTotal => 'Spese di quest’anno';

  @override
  String get chartDaily => 'Spese giornaliere (30 g)';

  @override
  String get chartByCategory => 'Per categoria';

  @override
  String get chartByMerchant => 'Per esercente';

  @override
  String get noMerchant => 'Nessun esercente';

  @override
  String get otherMerchants => 'Altro';

  @override
  String get chartMonthly => 'Entrate e spese (6 mesi)';

  @override
  String get nextYear => 'Anno successivo';

  @override
  String get previousYear => 'Anno precedente';

  @override
  String get pickMonth => 'Scegli mese';

  @override
  String get chartMonthTotals => 'Entrate e spese mensili';

  @override
  String get chartPace => 'Questo mese e il mese scorso';

  @override
  String get chartWeekday =>
      'Per giorno della settimana (media giornaliera su 12 settimane)';

  @override
  String get thisMonth => 'Questo mese';

  @override
  String get lastMonth => 'Mese scorso';

  @override
  String get recentActivity => 'Attività recente';

  @override
  String get homePage => 'Pagina iniziale';

  @override
  String get homePageSubtitle =>
      'Scegli cosa mostrare nella Home e in quale ordine';

  @override
  String get homePageHint =>
      'Trascina una riga dalla maniglia per spostarla. Disattiva ciò che non ti serve nella Home.';

  @override
  String get homeTotals => 'Totali (mese e anno)';

  @override
  String get homeLoansOff =>
      'Disattivando questa voce, i prestiti vengono nascosti e restano memorizzati';

  @override
  String get noTransactionsYet => 'Nessuna transazione per ora';

  @override
  String get noData => 'Nessun dato';

  @override
  String get noExpensesYet => 'Nessuna spesa per ora';

  @override
  String get addByVoice => 'Aggiungi con la voce';

  @override
  String get addTransaction => 'Aggiungi transazione';

  @override
  String get searchTransactions => 'Cerca transazioni…';

  @override
  String get search => 'Cerca…';

  @override
  String get noTransactionsHint =>
      'Tocca Aggiungi per registrare il primo movimento.';

  @override
  String get noMatchingTransactions => 'Nessun risultato';

  @override
  String get noMatchingTransactionsHint =>
      'Prova altre parole o rimuovi un filtro.';

  @override
  String get deleteTransactionTitle => 'Eliminare la transazione?';

  @override
  String addFailed(String error) {
    return 'Impossibile aggiungere: $error';
  }

  @override
  String updateFailed(String error) {
    return 'Impossibile aggiornare: $error';
  }

  @override
  String get editTransaction => 'Modifica transazione';

  @override
  String get newTransaction => 'Nuova transazione';

  @override
  String get checkAndSave => 'Verifica e salva';

  @override
  String dateToday(String date) {
    return 'Oggi · $date';
  }

  @override
  String dateYesterday(String date) {
    return 'Ieri · $date';
  }

  @override
  String enterPositiveAmount(int decimals) {
    String _temp0 = intl.Intl.pluralLogic(
      decimals,
      locale: localeName,
      other:
          'Inserisci un importo maggiore di zero con al massimo $decimals decimali.',
      one: 'Inserisci un importo maggiore di zero con al massimo 1 decimale.',
      zero: 'Inserisci un importo intero maggiore di zero.',
    );
    return '$_temp0';
  }

  @override
  String get enterAmount => 'Inserisci un importo';

  @override
  String get enterDescription => 'Inserisci una descrizione';

  @override
  String get enterName => 'Inserisci un nome';

  @override
  String get chooseCategory => 'Scegli una categoria';

  @override
  String activeBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budget attivi',
      one: '1 budget attivo',
      zero: 'Nessun budget attivo',
    );
    return '$_temp0';
  }

  @override
  String get newBudget => 'Nuovo budget';

  @override
  String get editBudget => 'Modifica budget';

  @override
  String get noBudgets => 'Nessun budget impostato';

  @override
  String get noBudgetsHint =>
      'Imposta un limite settimanale o mensile per una o più categorie per tenere sotto controllo le spese.';

  @override
  String deleteBudgetTitle(String category) {
    return 'Eliminare il budget per \"$category\"?';
  }

  @override
  String get deleteBudgetBody =>
      'Il limite di spesa verrà rimosso. Le transazioni esistenti non subiranno modifiche.';

  @override
  String periodThisWeek(String range) {
    return 'Questa settimana · $range';
  }

  @override
  String periodThisMonth(String month) {
    return 'Questo mese · $month';
  }

  @override
  String overBudgetBy(String amount) {
    return 'Budget superato di $amount';
  }

  @override
  String amountRemaining(String amount) {
    return 'Restano $amount';
  }

  @override
  String get weeklyLimit => 'Limite settimanale';

  @override
  String get monthlyLimit => 'Limite mensile';

  @override
  String get freqWeekly => 'Settimanale';

  @override
  String get freqBiweekly => 'Ogni due settimane';

  @override
  String get freqMonthly => 'Mensile';

  @override
  String get freqQuarterly => 'Trimestrale';

  @override
  String get freqYearly => 'Annuale';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi ricorrenti',
      one: '1 elemento ricorrente',
      zero: 'Nessun elemento ricorrente',
    );
    return '$_temp0';
  }

  @override
  String get newRecurring => 'Nuovo ricorrente';

  @override
  String get noRecurring => 'Nessun elemento ricorrente';

  @override
  String get noRecurringHint =>
      'Aggiungi stipendio, affitto, abbonamenti e bollette per vedere le prossime scadenze.';

  @override
  String postedAsTransaction(String name) {
    return '\"$name\" registrato come transazione';
  }

  @override
  String postFailed(String error) {
    return 'Registrazione non riuscita: $error';
  }

  @override
  String get deleteRecurringBody =>
      'Questo elemento ricorrente verrà rimosso. L’operazione è irreversibile.';

  @override
  String get frequency => 'Frequenza';

  @override
  String get nextDue => 'Prossima scadenza';

  @override
  String get status => 'Stato';

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Scaduto da $days giorni',
      one: 'Scaduto da 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get dueToday => 'In scadenza oggi';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In scadenza tra $days giorni',
      one: 'In scadenza tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get inactive => 'Inattivo';

  @override
  String get paused => 'In pausa';

  @override
  String get postAsTransaction => 'Registra come transazione';

  @override
  String get postAsTransactionHint =>
      'Lo registra oggi in Attività al posto della prossima scadenza';

  @override
  String recurringSuffix(String name) {
    return '$name (ricorrente)';
  }

  @override
  String get newRecurringItem => 'Nuovo elemento ricorrente';

  @override
  String get editRecurringItem => 'Modifica elemento ricorrente';

  @override
  String get firstDueDate => 'Prima scadenza';

  @override
  String get active => 'Attivo';

  @override
  String get showingInList => 'Visibile nell’elenco';

  @override
  String get hiddenFromList => 'Nascosto dall’elenco';

  @override
  String get categories => 'Categorie';

  @override
  String get categoriesSubtitle => 'Categorie di entrata e di spesa';

  @override
  String get deleteCategoryBody =>
      'Le transazioni con questa categoria resteranno senza categoria. La categoria verrà rimossa dai budget e i budget senza categorie verranno eliminati. L’operazione è irreversibile.';

  @override
  String categoriesShown(int shown, int total) {
    return '$shown di $total categorie';
  }

  @override
  String get newCategory => 'Nuova categoria';

  @override
  String get editCategory => 'Modifica categoria';

  @override
  String get noCategories => 'Nessuna categoria';

  @override
  String get noExpenseCategories => 'Nessuna categoria di spesa';

  @override
  String get noIncomeCategories => 'Nessuna categoria di entrata';

  @override
  String get noCategoriesHint =>
      'Creane una per iniziare ad assegnare categorie alle transazioni.';

  @override
  String get merchants => 'Esercenti';

  @override
  String get merchantsSubtitle =>
      'Nomi delle controparti delle tue transazioni';

  @override
  String merchantsShown(int count) {
    return '$count esercenti';
  }

  @override
  String get newMerchant => 'Nuovo esercente';

  @override
  String get editMerchant => 'Modifica esercente';

  @override
  String get noMerchants => 'Nessun esercente per ora';

  @override
  String get noMerchantsHint =>
      'Creane uno e comparirà nei suggerimenti del modulo delle transazioni.';

  @override
  String get deleteMerchantBody =>
      'Verrà rimosso solo dall’elenco. Le transazioni passate manterranno il nome.';

  @override
  String get merchantNotFound => 'Esercente non trovato. Crearlo?';

  @override
  String get createMerchant => 'Crea';

  @override
  String get duplicateMerchant => 'Questo esercente esiste già';

  @override
  String get name => 'Nome';

  @override
  String get color => 'Colore';

  @override
  String get settingsData => 'Dati';

  @override
  String get settingsGeneral => 'Generali';

  @override
  String get language => 'Lingua';

  @override
  String get theme => 'Tema';

  @override
  String themeName(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'system': 'Predefinito di sistema',
      'light': 'Chiaro',
      'dark': 'Scuro',
      'black': 'Nero (AMOLED)',
      'other': '$theme',
    });
    return '$_temp0';
  }

  @override
  String get currency => 'Valuta';

  @override
  String currencyName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'JOD': 'Dinaro giordano',
      'SAR': 'Riyal saudita',
      'AED': 'Dirham degli Emirati Arabi Uniti',
      'KWD': 'Dinaro kuwaitiano',
      'QAR': 'Riyal qatariota',
      'BHD': 'Dinaro bahreinita',
      'OMR': 'Rial omanita',
      'EGP': 'Sterlina egiziana',
      'IQD': 'Dinaro iracheno',
      'LBP': 'Lira libanese',
      'SYP': 'Lira siriana',
      'MAD': 'Dirham marocchino',
      'DZD': 'Dinaro algerino',
      'TND': 'Dinaro tunisino',
      'LYD': 'Dinaro libico',
      'YER': 'Rial yemenita',
      'SDG': 'Sterlina sudanese',
      'USD': 'Dollaro statunitense',
      'EUR': 'Euro',
      'GBP': 'Sterlina britannica',
      'TRY': 'Lira turca',
      'INR': 'Rupia indiana',
      'PKR': 'Rupia pakistana',
      'CAD': 'Dollaro canadese',
      'AUD': 'Dollaro australiano',
      'CHF': 'Franco svizzero',
      'JPY': 'Yen giapponese',
      'CNY': 'Yuan cinese',
      'SEK': 'Corona svedese',
      'HKD': 'Dollaro di Hong Kong',
      'IDR': 'Rupia indonesiana',
      'MRU': 'Ouguiya mauritana',
      'DJF': 'Franco gibutiano',
      'SOS': 'Scellino somalo',
      'KMF': 'Franco comoriano',
      'SGD': 'Dollaro di Singapore',
      'KRW': 'Won sudcoreano',
      'NOK': 'Corona norvegese',
      'NZD': 'Dollaro neozelandese',
      'MXN': 'Peso messicano',
      'TWD': 'Nuovo dollaro taiwanese',
      'ZAR': 'Rand sudafricano',
      'BRL': 'Real brasiliano',
      'DKK': 'Corona danese',
      'PLN': 'Złoty polacco',
      'THB': 'Baht thailandese',
      'CZK': 'Corona ceca',
      'HUF': 'Fiorino ungherese',
      'CLP': 'Peso cileno',
      'PHP': 'Peso filippino',
      'MYR': 'Ringgit malese',
      'RON': 'Leu romeno',
      'RUB': 'Rublo russo',
      'COP': 'Peso colombiano',
      'PEN': 'Sol peruviano',
      'ARS': 'Peso argentino',
      'BGN': 'Lev bulgaro',
      'NGN': 'Naira nigeriana',
      'ISK': 'Corona islandese',
      'VND': 'Dong vietnamita',
      'BDT': 'Taka bengalese',
      'UAH': 'Grivnia ucraina',
      'KES': 'Scellino keniota',
      'RSD': 'Dinaro serbo',
      'ALL': 'Lek albanese',
      'BAM': 'Marco convertibile della Bosnia-Erzegovina',
      'MKD': 'Dinaro macedone',
      'MDL': 'Leu moldavo',
      'BYN': 'Rublo bielorusso',
      'LKR': 'Rupia dello Sri Lanka',
      'NPR': 'Rupia nepalese',
      'MVR': 'Rufiyaa maldiviana',
      'AFN': 'Afghani afgano',
      'MMK': 'Kyat del Myanmar',
      'KHR': 'Riel cambogiano',
      'LAK': 'Kip laotiano',
      'MNT': 'Tögrög mongolo',
      'BND': 'Dollaro del Brunei',
      'MOP': 'Pataca di Macao',
      'KZT': 'Tenge kazako',
      'UZS': 'Som uzbeko',
      'KGS': 'Som kirghiso',
      'TJS': 'Somoni tagiko',
      'AZN': 'Manat azero',
      'GEL': 'Lari georgiano',
      'AMD': 'Dram armeno',
      'ETB': 'Birr etiope',
      'UGX': 'Scellino ugandese',
      'TZS': 'Scellino tanzaniano',
      'RWF': 'Franco ruandese',
      'GHS': 'Cedi ghanese',
      'XOF': 'Franco CFA dell’Africa occidentale',
      'XAF': 'Franco CFA dell’Africa centrale',
      'ZMW': 'Kwacha zambiano',
      'MUR': 'Rupia mauriziana',
      'DOP': 'Peso dominicano',
      'GTQ': 'Quetzal guatemalteco',
      'CRC': 'Colón costaricano',
      'UYU': 'Peso uruguaiano',
      'BOB': 'Boliviano',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get noCurrencyMatches => 'Nessuna valuta corrispondente';

  @override
  String get currencyChangeNote =>
      'Gli importi non vengono convertiti: 12,5 resta 12,5 nella nuova valuta.';

  @override
  String get languageSystem => 'Predefinita di sistema';

  @override
  String get voiceDownloading => 'Download del modello vocale…';

  @override
  String get voiceListening => 'In ascolto…';

  @override
  String get voiceStarting => 'Avvio…';

  @override
  String get voiceTitle => 'Inserimento vocale';

  @override
  String voiceDownloadNote(int mb) {
    return 'Download una tantum di circa $mb MB. In seguito l’inserimento vocale funziona offline.';
  }

  @override
  String get voiceHint =>
      'Prova in inglese: \"Spent 3.5 on lunch at Reem\"\n\"Received 500 from Acme yesterday\"';

  @override
  String get voiceDidntCatch => 'Non ho capito. Tocca il microfono e riprova.';

  @override
  String get voiceMicPermissionOff =>
      'Il permesso per il microfono è disattivato. Consentilo in Impostazioni → App → Pocket Sense.';

  @override
  String get voiceNeedsConnection =>
      'Su questo telefono il riconoscimento vocale richiede una connessione o un pacchetto vocale inglese offline.';

  @override
  String voiceFailed(String detail) {
    return 'Riconoscimento vocale non riuscito ($detail).';
  }

  @override
  String get voiceUnavailable =>
      'Il riconoscimento vocale non è disponibile su questo telefono.';

  @override
  String get voiceModelDownloadFailed =>
      'Impossibile scaricare il modello vocale. Verifica la connessione e riprova.';

  @override
  String voiceCouldntStart(String detail) {
    return 'Impossibile avviare il riconoscimento vocale ($detail).';
  }

  @override
  String get voiceNeedsParecord =>
      'Impossibile aprire il microfono: l’inserimento vocale richiede parecord (di PulseAudio o degli strumenti pulse di PipeWire).';

  @override
  String voiceMicOpenFailed(String detail) {
    return 'Impossibile aprire il microfono ($detail).';
  }

  @override
  String voiceMicStopped(String detail) {
    return 'Il microfono si è arrestato ($detail).';
  }

  @override
  String get backup => 'Backup';

  @override
  String get exportData => 'Esporta backup';

  @override
  String get exportDataSubtitle => 'Salva tutto in un file';

  @override
  String get encryptBackupTitle => 'Crittografare questo backup?';

  @override
  String get encryptBackupBody =>
      'Consigliato. Senza password, chiunque ottenga il file può leggerne tutto il contenuto.';

  @override
  String get encryptAction => 'Crittografa';

  @override
  String get dontEncryptAction => 'Non crittografare';

  @override
  String get importData => 'Importa backup';

  @override
  String get importDataSubtitle => 'Sostituisci tutto con un file di backup';

  @override
  String get importTransactions => 'Importa transazioni';

  @override
  String get importTransactionsSubtitle => 'Aggiungi movimenti da un file CSV';

  @override
  String get exportTransactions => 'Esporta transazioni';

  @override
  String get exportTransactionsSubtitle =>
      'Salva tutti i movimenti in un file CSV per un foglio di calcolo, includendo se vuoi i trasferimenti tra conti.';

  @override
  String get importCsv => 'Importa CSV';

  @override
  String get exportCsv => 'Esporta CSV';

  @override
  String get csvSaved => 'File CSV salvato.';

  @override
  String get csvCantImportTitle => 'Nessun dato importato';

  @override
  String csvMissingColumns(String columns) {
    return 'La prima riga deve contenere queste colonne: $columns.';
  }

  @override
  String csvLayoutHint(String columns) {
    return 'Esporta prima un file per vedere il formato: colonne $columns, date come 2026-11-08, tipo income o expense, importi come 12.5.';
  }

  @override
  String get csvNotUtf8 =>
      'Il file non è in formato UTF-8. In Excel salvalo come \"CSV UTF-8\".';

  @override
  String get csvRowsFound => 'righe trovate';

  @override
  String get csvWillImport => 'da importare';

  @override
  String get csvDuplicate => 'duplicata';

  @override
  String get csvRejected => 'rifiutata';

  @override
  String get csvPreviewNote =>
      'Niente viene salvato fino all’importazione. Le categorie sono associate per nome; se una categoria non esiste, il movimento resta senza categoria. Tocca un numero per vedere solo quelle righe.';

  @override
  String get csvColDate => 'Data';

  @override
  String get csvColAmount => 'Importo';

  @override
  String get csvColDetails => 'Dettagli';

  @override
  String get csvColStatus => 'Stato';

  @override
  String get csvNew => 'Nuova';

  @override
  String get csvDuplicateTag => 'Duplicata';

  @override
  String get csvRejectedTag => 'Rifiutata';

  @override
  String get csvProblemDate => 'La data deve avere un formato come 2026-11-08.';

  @override
  String get csvProblemType =>
      'Il tipo deve essere income, expense o transfer.';

  @override
  String get csvProblemNoAmount =>
      'Nessun importo nella colonna degli importi.';

  @override
  String get csvProblemAmount =>
      'L’importo deve essere un numero maggiore di zero.';

  @override
  String get csvProblemDecimalComma =>
      'Usa il punto decimale: 12.5 invece di 12,5.';

  @override
  String get csvLayoutTitle => 'Formato del file';

  @override
  String get csvRuleDate => 'date: anno-mese-giorno, per esempio 2026-11-08.';

  @override
  String get csvRuleType => 'type: income, expense o transfer.';

  @override
  String get csvRuleAmount =>
      'amount: maggiore di 0, con il punto decimale (12.75). Le virgole separano solo le migliaia (1,250). Non usare il segno meno: il tipo indica se si tratta di una spesa.';

  @override
  String get csvRuleOptional =>
      'category, merchant e account possono essere vuoti. Un conto vuoto o sconosciuto indica il conto predefinito. Le colonne possono essere in qualsiasi ordine e quelle aggiuntive vengono ignorate.';

  @override
  String get csvExample => 'Esempio';

  @override
  String get csvNoRowsHere => 'Nessuna riga qui.';

  @override
  String csvImportN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count transazioni',
      one: 'Importa 1 transazione',
      zero: 'Nessun dato da importare',
    );
    return '$_temp0';
  }

  @override
  String get importCategories => 'Importa categorie';

  @override
  String get importMerchants => 'Importa esercenti';

  @override
  String csvImportCategoriesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count categorie',
      one: 'Importa 1 categoria',
      zero: 'Nessun dato da importare',
    );
    return '$_temp0';
  }

  @override
  String csvImportMerchantsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count esercenti',
      one: 'Importa 1 esercente',
      zero: 'Nessun dato da importare',
    );
    return '$_temp0';
  }

  @override
  String get csvPreviewNoteNames =>
      'Niente viene salvato fino all’importazione. I nomi già presenti vengono ignorati, indipendentemente da maiuscole e minuscole. Tocca un numero per vedere solo quelle righe.';

  @override
  String get csvColName => 'Nome';

  @override
  String get csvColType => 'Tipo';

  @override
  String get csvColColor => 'Colore';

  @override
  String get csvProblemName => 'Il nome è vuoto.';

  @override
  String get csvProblemColor => 'Il colore deve avere un formato come #4f46e5.';

  @override
  String get csvRuleName => 'name: la categoria, una per riga.';

  @override
  String get csvRuleColor =>
      'color: facoltativo, per esempio #4f46e5. Senza un colore, la categoria sarà grigia.';

  @override
  String get csvRuleMerchant =>
      'name: l’esercente, uno per riga. I nomi con spazi restano interi.';

  @override
  String get csvSumCategoriesAdded => 'Categorie aggiunte';

  @override
  String get csvSumMerchantsAdded => 'Esercenti aggiunti';

  @override
  String get csvSumAlreadyThere => 'Già presenti nell’elenco';

  @override
  String get csvImporting => 'Importazione…';

  @override
  String csvImportingDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe. I duplicati e le righe rifiutate vengono ignorati.',
      one: '1 riga. I duplicati e le righe rifiutate vengono ignorati.',
    );
    return '$_temp0';
  }

  @override
  String get csvImportComplete => 'Importazione completata';

  @override
  String get csvImportCompleteBody =>
      'I movimenti sono salvati e crittografati come tutti gli altri dati di Pocket Sense.';

  @override
  String get csvSumAdded => 'Transazioni aggiunte';

  @override
  String get csvSumDuplicates => 'Duplicati ignorati';

  @override
  String get csvSumRejected => 'Righe rifiutate';

  @override
  String get csvSumCategories => 'Categorie associate';

  @override
  String get csvSumMerchants => 'Nuovi esercenti salvati';

  @override
  String get csvSumUncategorized => 'Righe senza categoria';

  @override
  String get exportDone => 'Backup salvato.';

  @override
  String exportFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get importConfirmTitle => 'Sostituire tutti i dati?';

  @override
  String get importConfirmBody =>
      'Tutti i dati attuali di Pocket Sense verranno sostituiti dal backup. L’operazione è irreversibile.';

  @override
  String get importAction => 'Sostituisci';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count record ripristinati.',
      one: '1 record ripristinato.',
    );
    return '$_temp0';
  }

  @override
  String get backupNotJson =>
      'Il file non è un JSON valido, quindi non è stato modificato nulla.';

  @override
  String get backupNotABackup =>
      'Questo file non è un backup di Pocket Sense, quindi non è stato modificato nulla.';

  @override
  String get backupTooNew =>
      'Questo backup proviene da una versione più recente di Pocket Sense. Aggiorna l’app e riprova.';

  @override
  String backupWrongCurrency(String currency) {
    return 'Il backup usa una valuta non supportata da Pocket Sense ($currency), quindi non è stato modificato nulla.';
  }

  @override
  String backupBadData(String detail) {
    return 'Il backup contiene dati non validi, quindi non è stato modificato nulla. ($detail)';
  }

  @override
  String backupReadFailed(String error) {
    return 'Impossibile leggere il file: $error';
  }

  @override
  String get backupPassword => 'Password del backup';

  @override
  String get backupPasswordSubtitle => 'Crittografa i file di backup';

  @override
  String get chooseBackupPassword => 'Scegli una password per il backup';

  @override
  String get backupPasswordWarning =>
      'I backup vengono crittografati con questa password. Pocket Sense la ricorda su questo dispositivo, ma ti servirà per ripristinare un backup altrove. Se la dimentichi, non potrai aprire i backup.';

  @override
  String get backupPasswordChangeNote =>
      'I backup già creati mantengono la password usata al momento della creazione.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get repeatPasswordLabel => 'Ripeti la password';

  @override
  String passwordTooShort(int min) {
    return 'Usa almeno $min caratteri';
  }

  @override
  String get passwordsDontMatch => 'Le password non coincidono';

  @override
  String get backupPasswordSaved => 'Password del backup salvata.';

  @override
  String get encryptedBackupTitle => 'Questo backup è crittografato';

  @override
  String get encryptedBackupBody => 'Inserisci la password usata per crearlo.';

  @override
  String get backupWrongPassword =>
      'Password errata o file danneggiato. Non è stato modificato nulla.';

  @override
  String get preparingBackup => 'Crittografia del backup…';

  @override
  String get unlock => 'Sblocca';

  @override
  String get autoBackup => 'Backup automatico';

  @override
  String get autoBackupOff => 'Disattivato';

  @override
  String autoBackupOn(String folder) {
    return 'Ogni giorno, in $folder';
  }

  @override
  String autoBackupLast(String date) {
    return 'Ultimo backup: $date';
  }

  @override
  String autoBackupFailed(String error) {
    return 'Ultimo backup automatico non riuscito: $error';
  }

  @override
  String get autoBackupFolderUnusable =>
      'Pocket Sense non può scrivere in quella cartella. Su Android scegline una dentro Documenti o Download.';

  @override
  String get security => 'Sicurezza';

  @override
  String get appLock => 'Blocco dell’app';

  @override
  String get appLockSubtitle => 'Richiedi un PIN all’apertura di Pocket Sense';

  @override
  String get changePin => 'Cambia PIN';

  @override
  String get useBiometrics => 'Sblocca con impronta o volto';

  @override
  String get hideAmounts => 'Nascondi importi';

  @override
  String get hideAmountsSubtitle =>
      'Mostra ••• per ogni importo finché non tocchi l’icona dell’occhio';

  @override
  String get showAmounts => 'Mostra importi';

  @override
  String get privateScreen => 'Schermata privata';

  @override
  String get privateScreenSubtitle =>
      'Nascondi Pocket Sense dalle app recenti e blocca screenshot e registrazioni dello schermo';

  @override
  String get enterPin => 'Inserisci il PIN';

  @override
  String get enterCurrentPin => 'Inserisci il PIN attuale';

  @override
  String get chooseNewPin => 'Scegli un PIN (4–6 cifre)';

  @override
  String get confirmNewPin => 'Inserisci di nuovo il PIN';

  @override
  String get pinsDontMatch => 'I PIN non coincidono. Riprova.';

  @override
  String get pinSet => 'Blocco dell’app attivato.';

  @override
  String get pinChanged => 'PIN modificato.';

  @override
  String wrongPin(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'PIN errato. Restano $remaining tentativi prima dell’attesa.',
      one: 'PIN errato. Resta 1 tentativo prima dell’attesa.',
      zero: 'PIN errato.',
    );
    return '$_temp0';
  }

  @override
  String tooManyAttempts(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Troppi PIN errati. Riprova tra $seconds secondi.',
      one: 'Troppi PIN errati. Riprova tra 1 secondo.',
    );
    return '$_temp0';
  }

  @override
  String get continueAction => 'Continua';

  @override
  String get forgotPin => 'PIN dimenticato?';

  @override
  String get forgotPinBody =>
      'Il PIN non può essere recuperato. Per accedere di nuovo devi cancellare tutti i dati su questo dispositivo e ricominciare. Se hai un file di backup, potrai importarlo in seguito.';

  @override
  String get biometricReason => 'Sblocca Pocket Sense';

  @override
  String get biometricUnlock => 'Usa impronta o volto';

  @override
  String get deleteDigit => 'Elimina cifra';

  @override
  String onboardingStep(int step, int total) {
    return 'Passaggio $step di $total';
  }

  @override
  String get welcomeTitle => 'Benvenuto in Pocket Sense';

  @override
  String get welcomeBody =>
      'I tuoi dati finanziari restano crittografati su questo dispositivo. Non vengono caricati da nessuna parte.';

  @override
  String get startFresh => 'Ricomincia da zero';

  @override
  String get startFreshSubtitle =>
      'Inizia con dati vuoti e categorie predefinite';

  @override
  String get importBackupOption => 'Importa un backup';

  @override
  String get importBackupOptionSubtitle =>
      'Ripristina i dati da un file di backup di Pocket Sense';

  @override
  String get backupLaterHint =>
      'Puoi importare o esportare in qualsiasi momento da Impostazioni → Backup.';

  @override
  String get secureTitle => 'Proteggi i tuoi dati';

  @override
  String get secureBody =>
      'Imposta un PIN affinché solo tu possa aprire Pocket Sense.';

  @override
  String get setPin => 'Imposta un PIN';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get securityLaterHint =>
      'Puoi cambiare questa impostazione in qualsiasi momento da Impostazioni → Sicurezza.';

  @override
  String get biometricOfferTitle => 'Sbloccare con impronta o volto?';

  @override
  String get biometricOfferBody =>
      'Usa l’impronta o il volto invece di digitare il PIN. Il PIN continuerà a funzionare.';

  @override
  String get turnOn => 'Attiva';

  @override
  String get notNow => 'Non ora';

  @override
  String get about => 'Informazioni';

  @override
  String get sponsor => 'Sostieni Pocket Sense';

  @override
  String get sponsorSubtitle => 'Sostieni lo sviluppo su GitHub Sponsors';

  @override
  String get aboutDescription =>
      'Un gestore di finanze personali riservato e utilizzabile offline. I dati restano crittografati sul dispositivo.';

  @override
  String get aboutLegalese =>
      '© 2026 software-ace\nSoftware libero con licenza GNU GPL v3 o successiva.';

  @override
  String get syncSection => 'Sincronizzazione';

  @override
  String get syncToggle => 'Sincronizza con gli altri dispositivi';

  @override
  String get syncToggleSubtitle =>
      'Mantiene Pocket Sense allineato sui tuoi dispositivi tramite la tua rete Wi-Fi. Nulla passa da Internet.';

  @override
  String get syncDeviceName => 'Nome di questo dispositivo';

  @override
  String get syncDeviceNameHint => 'Gli altri dispositivi vedono questo nome';

  @override
  String get syncPairDevice => 'Associa un dispositivo';

  @override
  String get syncPairDeviceSubtitle =>
      'Apri questa schermata su entrambi i dispositivi, sulla stessa rete Wi-Fi';

  @override
  String syncVisibleAs(String name) {
    return 'Gli altri dispositivi vedono questo dispositivo come $name';
  }

  @override
  String get syncPairHelp =>
      'Apri anche sull’altro dispositivo Impostazioni → Sincronizzazione → Associa un dispositivo, poi toccalo qui sotto.';

  @override
  String get syncLooking => 'Ricerca dei dispositivi…';

  @override
  String get syncNotFoundHint =>
      'Non compare nulla? Verifica che:\n• entrambi i dispositivi siano sulla stessa rete Wi-Fi (le reti ospiti spesso impediscono il collegamento)\n• questa schermata sia aperta su entrambi\n• su Linux il firewall consenta la porta 47823 (TCP e UDP)';

  @override
  String get syncPairedTag => 'Associato';

  @override
  String get syncConnecting => 'Connessione…';

  @override
  String get syncCodeTitle => 'Verifica il codice';

  @override
  String syncCodeBody(String name) {
    return 'Assicurati che $name mostri lo stesso codice:';
  }

  @override
  String syncIncomingTitle(String name) {
    return '$name vuole associarsi';
  }

  @override
  String get syncCodesMatch => 'I codici coincidono';

  @override
  String get syncCodesDiffer => 'Non coincidono';

  @override
  String syncWaitingFor(String name) {
    return 'In attesa della conferma di $name…';
  }

  @override
  String syncPairedWith(String name) {
    return 'Associato a $name';
  }

  @override
  String get syncFirstTitle => 'Entrambi i dispositivi contengono dati';

  @override
  String syncFirstBody(String name) {
    return 'Vuoi unire i dati o sostituire quelli di questo dispositivo con i dati di $name?';
  }

  @override
  String get syncCombine => 'Unisci';

  @override
  String get syncReplace => 'Sostituisci i dati di questo dispositivo';

  @override
  String get syncReplaceTitle => 'Sostituire i dati di questo dispositivo?';

  @override
  String syncReplaceBody(String name) {
    return 'Tutto ciò che è su questo dispositivo verrà cancellato e sostituito con i dati di $name. L’operazione è irreversibile. Potresti prima esportare un backup.';
  }

  @override
  String get syncReplaceAction => 'Sostituisci';

  @override
  String get syncErrUnreachable =>
      'Impossibile raggiungere il dispositivo. Pocket Sense è aperto ed è sulla stessa rete Wi-Fi?';

  @override
  String get syncErrDeclined => 'Associazione rifiutata o scaduta.';

  @override
  String get syncErrBusy =>
      'Il dispositivo si sta associando a un altro. Riprova tra poco.';

  @override
  String get syncErrVersion =>
      'Aggiorna Pocket Sense alla stessa versione su entrambi i dispositivi.';

  @override
  String syncErrCurrency(String currency) {
    return 'L’altro dispositivo usa $currency. Scegli la stessa valuta su entrambi in Impostazioni → Generali.';
  }

  @override
  String get syncErrCode => 'Associazione annullata.';

  @override
  String syncErrFailed(String detail) {
    return 'Associazione non riuscita: $detail';
  }

  @override
  String syncStateSynced(String when) {
    return 'Sincronizzato $when';
  }

  @override
  String get syncStateNever => 'Non ancora sincronizzato';

  @override
  String get syncStateSyncing => 'Sincronizzazione…';

  @override
  String get syncStateUnreachable => 'Non trovato su questa rete';

  @override
  String get syncStateNeedsUpdate =>
      'Aggiorna Pocket Sense alla stessa versione su entrambi i dispositivi';

  @override
  String get syncStateOtherCurrency =>
      'Usa un’altra valuta: scegli la stessa su entrambi i dispositivi';

  @override
  String get syncStateNotPaired =>
      'Il dispositivo non è più associato a questo. Rimuovi l’associazione qui, poi associalo di nuovo.';

  @override
  String get syncStateFailed => 'Ultima sincronizzazione non riuscita';

  @override
  String syncLastSeen(String state, String when) {
    return '$state · ultima sincronizzazione $when';
  }

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncUnpair => 'Rimuovi associazione';

  @override
  String syncUnpairTitle(String name) {
    return 'Rimuovere l’associazione con $name?';
  }

  @override
  String get syncUnpairBody =>
      'I dati restano su entrambi i dispositivi. Le modifiche non verranno più condivise.';

  @override
  String syncArrived(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche',
      one: '1 modifica',
    );
    return '$_temp0 da $name';
  }

  @override
  String get importConfirmSynced =>
      'I dispositivi sincronizzati riceveranno gli stessi dati alla prossima sincronizzazione.';

  @override
  String syncStartFailed(String detail) {
    return 'Impossibile avviare la sincronizzazione: $detail';
  }

  @override
  String get loans => 'Prestiti';

  @override
  String get owedToYou => 'A tuo favore';

  @override
  String get youOwe => 'Devi restituire';

  @override
  String get owesYou => 'Ti deve';

  @override
  String get loanEven => 'In pari';

  @override
  String get loansUnsettled => 'Da saldare';

  @override
  String get loansSettled => 'Saldati';

  @override
  String get newLoan => 'Nuovo prestito';

  @override
  String get editLoan => 'Modifica prestito';

  @override
  String get loanTitle => 'Prestito';

  @override
  String get iLent => 'Ho prestato';

  @override
  String get iBorrowed => 'Ho ricevuto in prestito';

  @override
  String get loanPerson => 'Persona';

  @override
  String get enterPerson => 'Inserisci un nome';

  @override
  String get dueDateOptional => 'Scadenza (facoltativa)';

  @override
  String get clearDueDate => 'Rimuovi scadenza';

  @override
  String dueOn(String date) {
    return 'Scadenza $date';
  }

  @override
  String overdueSince(String date) {
    return 'Scaduto · scadenza $date';
  }

  @override
  String lentOn(String date) {
    return 'Hai prestato · $date';
  }

  @override
  String borrowedOn(String date) {
    return 'Hai ricevuto in prestito · $date';
  }

  @override
  String youLentPerson(String name) {
    return 'Hai prestato a $name';
  }

  @override
  String youBorrowedFrom(String name) {
    return 'Hai ricevuto in prestito da $name';
  }

  @override
  String amountRepaid(String amount) {
    return '$amount restituiti';
  }

  @override
  String amountLeft(String amount) {
    return 'Restano $amount';
  }

  @override
  String get repayments => 'Rimborsi';

  @override
  String get noRepaymentsYet => 'Nessun rimborso per ora';

  @override
  String get recordRepayment => 'Registra rimborso';

  @override
  String get settleLoan => 'Salda';

  @override
  String get settleLoanTitle => 'Saldare questo prestito?';

  @override
  String settleLentBody(String person, String amount) {
    return 'Registra che $person ha restituito oggi i restanti $amount, aggiunge il movimento ad Attività e chiude il prestito.';
  }

  @override
  String settleBorrowedBody(String person, String amount) {
    return 'Registra che oggi hai restituito a $person i restanti $amount, aggiunge il movimento ad Attività e chiude il prestito.';
  }

  @override
  String repayUpTo(String amount) {
    return 'Fino a $amount';
  }

  @override
  String amountAtMost(String amount) {
    return 'Al massimo $amount, quanto resta';
  }

  @override
  String amountAtLeastRepaid(String amount) {
    return 'Almeno $amount, già restituiti';
  }

  @override
  String get deleteLoanTitle => 'Eliminare questo prestito?';

  @override
  String deleteLoanBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verranno eliminati anche i suoi $count movimenti in Attività.',
      one: 'Verrà eliminato anche il suo movimento in Attività.',
      zero: 'Non ha movimenti in Attività.',
    );
    return '$_temp0';
  }

  @override
  String get noLoansYet => 'Nessun prestito per ora';

  @override
  String get noLoansHint =>
      'Qui trovi il denaro che presti o ricevi in prestito e quanto resta da restituire.';

  @override
  String get noSettledLoans => 'Nessun prestito saldato';

  @override
  String get noOpenLoans => 'Non ci sono somme da restituire';

  @override
  String loanPaymentFor(String person) {
    return 'Pagamento per $person';
  }

  @override
  String loanPaymentFrom(String person) {
    return 'Pagamento da $person';
  }

  @override
  String get reminder => 'Promemoria';

  @override
  String get reminderOff => 'Disattivato';

  @override
  String get reminderSameDayDueTime => 'Il giorno stesso alla scadenza';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni prima',
      one: '1 giorno prima',
    );
    return '$_temp0';
  }

  @override
  String get reminderWeekBefore => '1 settimana prima';

  @override
  String get dueTime => 'Ora di scadenza';

  @override
  String get reminderPermissionOff =>
      'Le notifiche di Pocket Sense sono disattivate, quindi i promemoria non appariranno. Consentile in Impostazioni Android → App → Pocket Sense → Notifiche.';

  @override
  String get reminderBackgroundNote =>
      'Per ricevere i promemoria, consenti a Pocket Sense di avviarsi da sola (Avvio automatico) e di funzionare senza limiti della batteria.';

  @override
  String get reminderOpenSettings => 'Apri impostazioni';

  @override
  String get reminderDesktopNote =>
      'I promemoria appaiono mentre Pocket Sense è aperta. Quelli persi appaiono alla riapertura.';

  @override
  String get reminderTitle => 'Promemoria di pagamento';

  @override
  String get reminderChannel => 'Promemoria';

  @override
  String get reminderOpen => 'Apri';

  @override
  String get reminderCreate => 'Crea transazione';

  @override
  String get reminderDismiss => 'Chiudi';

  @override
  String reminderWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in scadenza tra $days giorni',
      one: 'in scadenza domani',
      zero: 'in scadenza oggi',
    );
    return '$_temp0';
  }

  @override
  String reminderLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'scaduto da $days giorni',
      one: 'scaduto da 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String reminderRecurring(String name, String when) {
    return 'Il tuo elemento $name è $when. Controlla Ricorrenti.';
  }

  @override
  String reminderRecurringAmount(String name, String amount, String when) {
    return 'Il tuo elemento $name ($amount) è $when. Controlla Ricorrenti.';
  }

  @override
  String reminderLoan(String person, String when) {
    return 'Il prestito con $person è $when.';
  }

  @override
  String reminderLent(String person, String amount, String when) {
    return '$person ti deve $amount, $when.';
  }

  @override
  String reminderBorrowed(String person, String amount, String when) {
    return 'Devi $amount a $person, $when.';
  }

  @override
  String get reminderAmounts => 'Importi nei promemoria';

  @override
  String get reminderAmountsSubtitle =>
      'Mostra gli importi nelle notifiche dei promemoria di ricorrenti e prestiti';

  @override
  String get widgetAmounts => 'Importi nei widget';

  @override
  String get widgetAmountsSubtitle =>
      'Mostra saldi e spese nei widget della schermata iniziale. Chiunque veda la schermata potrà leggerli.';

  @override
  String widgetSpentOn(String date) {
    return 'Speso il $date';
  }

  @override
  String get widgetChooseAccount => 'Tocca per scegliere un conto';

  @override
  String get widgetAmountsHint => 'Mostra importi in Impostazioni → Sicurezza';

  @override
  String get widgetStyle => 'Stile del widget';

  @override
  String get widgetStamp => 'Nascosto';

  @override
  String get widgetAmountHidden => 'Importo nascosto';

  @override
  String widgetStyleName(String style) {
    String _temp0 = intl.Intl.selectLogic(style, {
      'leather': 'Portafoglio in pelle',
      'coins': 'Riposo monete',
      'lcd': 'LCD tascabile',
      'receipt': 'Scontrino',
      'plain': 'Semplice',
      'other': '$style',
    });
    return '$_temp0';
  }

  @override
  String get widgetChooseTitle => 'Conto per questo widget';

  @override
  String get cashAccount => 'Contanti';

  @override
  String get account => 'Conto';

  @override
  String get accounts => 'Conti';

  @override
  String get accountsSubtitle =>
      'Aggiungi, rinomina, chiudi o elimina contanti, conti bancari, risparmi, carte e portafogli elettronici';

  @override
  String accountClosedName(String name) {
    return '$name (chiuso)';
  }

  @override
  String accountKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bank': 'Banca',
      'savings': 'Risparmi',
      'card': 'Carta',
      'ewallet': 'Portafoglio elettronico',
      'other': 'Contanti',
    });
    return '$_temp0';
  }

  @override
  String accountEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti',
      one: '1 movimento',
      zero: 'Nessun movimento',
    );
    return '$_temp0';
  }

  @override
  String get totalBalance => 'Saldo totale';

  @override
  String get balance => 'Saldo';

  @override
  String get transfer => 'Trasferimento';

  @override
  String get editTransfer => 'Modifica trasferimento';

  @override
  String get transferFrom => 'Da';

  @override
  String get transferTo => 'A';

  @override
  String get transferSwap => 'Scambia origine e destinazione';

  @override
  String get transferSame => 'Scegli due conti diversi.';

  @override
  String get transferAfter => 'Dopo questo trasferimento';

  @override
  String get transferNotIncome =>
      'I trasferimenti tra i tuoi conti non sono entrate né spese: totali, grafici e budget restano invariati.';

  @override
  String transferBelowZero(String name) {
    return 'Il saldo di $name scenderà sotto zero. Puoi comunque proseguire.';
  }

  @override
  String transferToAccount(String name) {
    return 'A $name';
  }

  @override
  String transferFromAccount(String name) {
    return 'Da $name';
  }

  @override
  String get deleteTransfer => 'Elimina trasferimento';

  @override
  String get manageAccounts => 'Gestisci';

  @override
  String get accountGone => 'Questo conto è stato eliminato.';

  @override
  String get incomeThisMonth => 'Entrate del mese';

  @override
  String get spentThisMonth => 'Uscite del mese';

  @override
  String get addEntry => 'Aggiungi movimento';

  @override
  String get openingBalance => 'Saldo iniziale';

  @override
  String get openingBalanceHint =>
      'Quanto contiene oggi. Non viene conteggiato come entrata. Per il debito di una carta, usa il segno meno: -120.';

  @override
  String get defaultBadge => 'Predefinito';

  @override
  String get newAccount => 'Nuovo conto';

  @override
  String get editAccount => 'Modifica conto';

  @override
  String get accountName => 'Nome';

  @override
  String get accountKindLabel => 'Tipo di conto';

  @override
  String get useForNewEntries => 'Usa per i nuovi movimenti';

  @override
  String get useForNewEntriesHint =>
      'Per cambiarlo, attiva questa opzione per un altro conto';

  @override
  String closedAccounts(int count) {
    return 'Chiusi · $count';
  }

  @override
  String get reopen => 'Riapri';

  @override
  String get closedAccountsNote =>
      'I conti chiusi conservano la cronologia, quindi grafici e totali passati restano invariati. Sono nascosti dalla Home, dai selettori dei conti e da Trasferimento.';

  @override
  String get lastAccountNote =>
      'Serve almeno un conto aperto, quindi questo rimane.';

  @override
  String get closeAccount => 'Chiudi conto';

  @override
  String get closeAccountHint =>
      'Conserva la cronologia. Nasconde il conto dalla Home, dai selettori e dai trasferimenti.';

  @override
  String closeAccountTitle(String name) {
    return 'Chiudere $name?';
  }

  @override
  String closeAccountMoney(String name, String amount) {
    return '$name contiene ancora $amount. Trasferiscili a:';
  }

  @override
  String closeAccountOwes(String name, String amount) {
    return '$name ha un debito di $amount. Saldalo con un trasferimento da:';
  }

  @override
  String closeAccountRecurring(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anche i suoi $count elementi ricorrenti verranno spostati lì.',
      one: 'Anche il suo elemento ricorrente verrà spostato lì.',
    );
    return '$_temp0';
  }

  @override
  String get closeAccountKeeps =>
      'I movimenti restano nella cronologia e nei grafici. Puoi riaprirlo in Impostazioni → Conti.';

  @override
  String get closeAccountConfirm => 'Chiudi';

  @override
  String get deleteAccount => 'Elimina conto';

  @override
  String deleteAccountTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String deleteAccountBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Non verrà eliminato nulla al suo interno: i suoi $count movimenti, i trasferimenti e il saldo iniziale saranno spostati a:',
      one: 'Non verrà eliminato nulla al suo interno: il movimento, i trasferimenti e il saldo iniziale saranno spostati a:',
      zero: 'Non verrà eliminato nulla al suo interno: i trasferimenti e il saldo iniziale saranno spostati a:',
    );
    return '$_temp0';
  }

  @override
  String get deleteAccountNoUndo =>
      'L’operazione è irreversibile, anche sui dispositivi associati. Hai solo smesso di usarlo? Puoi chiuderlo.';

  @override
  String get deleteAccountConfirm => 'Sposta ed elimina';

  @override
  String becomesDefaultIfDefault(String name) {
    return 'Se questo era il conto predefinito, $name diventerà quello predefinito.';
  }

  @override
  String get csvSumUnknownAccounts =>
      'Righe assegnate al conto predefinito (conto non trovato)';

  @override
  String get catCirclePayments => 'Versamenti al circolo';

  @override
  String get catCirclePayouts => 'Riscossioni dal circolo';

  @override
  String get circles => 'Circoli di risparmio';

  @override
  String get circleTitle => 'Circolo di risparmio';

  @override
  String get newCircle => 'Nuovo circolo';

  @override
  String get editCircle => 'Modifica circolo';

  @override
  String get circleName => 'Nome';

  @override
  String get enterCircleName => 'Inserisci un nome';

  @override
  String get circleContribution => 'Versamento per turno';

  @override
  String get circleRounds => 'Numero di partecipanti';

  @override
  String get circleYourTurn => 'Il tuo turno';

  @override
  String get circleFirstPayment => 'Primo versamento';

  @override
  String circleRoundsRange(int max) {
    return 'Da 2 a $max';
  }

  @override
  String circleTurnRange(int rounds) {
    return 'Da 1 a $rounds';
  }

  @override
  String get noCirclesYet => 'Nessun circolo di risparmio per ora';

  @override
  String get noCirclesHint =>
      'Tieni traccia dei circoli a cui partecipi: quanto versi a ogni turno, quando arriva il tuo e a che punto sei.';

  @override
  String get noActiveCircles => 'Nessun circolo in corso';

  @override
  String get noFinishedCircles => 'Nessun circolo terminato';

  @override
  String get circlesActive => 'In corso';

  @override
  String get circlesFinished => 'Terminati';

  @override
  String get circlesOweYou => 'I circoli ti devono';

  @override
  String get youOweCircles => 'Devi ai circoli';

  @override
  String get circleOwesYou => 'Il circolo ti deve';

  @override
  String get youOweCircle => 'Devi al circolo';

  @override
  String circleRoundOf(int round, int rounds) {
    return 'Turno $round di $rounds';
  }

  @override
  String circleTerms(String amount, int rounds, String frequency) {
    return '$amount × $rounds · $frequency';
  }

  @override
  String circleTurnOn(String date) {
    return 'Il tuo turno: $date';
  }

  @override
  String circlePayoutOf(String amount) {
    return 'Riscossione di $amount';
  }

  @override
  String get circleUpToTurn => 'Versi fino al tuo turno';

  @override
  String get circleAfterTurn => 'Versi dopo il tuo turno';

  @override
  String circlePaid(String amount) {
    return '$amount versati';
  }

  @override
  String get circleSchedule => 'Calendario';

  @override
  String get recordCirclePayment => 'Registra versamento';

  @override
  String get recordCirclePayout => 'Registra riscossione';

  @override
  String circlePayoutReceived(String amount) {
    return 'Riscossione ricevuta: $amount';
  }

  @override
  String get deleteCircleTitle => 'Eliminare questo circolo?';

  @override
  String circlePaymentTo(String name) {
    return 'Versamento a $name';
  }

  @override
  String circlePayoutFrom(String name) {
    return 'Riscossione da $name';
  }

  @override
  String reminderCircle(String name, String when) {
    return 'Il tuo versamento per $name è $when.';
  }

  @override
  String reminderCircleAmount(String name, String amount, String when) {
    return 'Il tuo versamento di $amount per $name è $when.';
  }

  @override
  String get homeCirclesOff =>
      'Disattivando questa voce, i circoli di risparmio vengono nascosti e restano memorizzati';

  @override
  String get vaultCreateTitle => 'Imposta una frase segreta';

  @override
  String get vaultCreateBody =>
      'Nessun portachiavi di sistema (come GNOME Keyring o KWallet) è in esecuzione. Pocket Sense conserva quindi le chiavi di crittografia in un file protetto da questa frase segreta. Dovrai digitarla ogni volta che apri l’app. Se la dimentichi, i dati non potranno essere recuperati.';

  @override
  String get vaultUnlockTitle => 'Inserisci la frase segreta';

  @override
  String get vaultUnlockBody =>
      'Pocket Sense conserva le chiavi di crittografia in un file protetto dalla frase segreta perché, al momento della configurazione, non era in esecuzione alcun portachiavi di sistema.';

  @override
  String get vaultPassphrase => 'Frase segreta';

  @override
  String get vaultRepeat => 'Ripeti la frase segreta';

  @override
  String get vaultMismatch => 'Le frasi segrete non coincidono';

  @override
  String get vaultWrong => 'Frase segreta errata';

  @override
  String get vaultForgot => 'Frase segreta dimenticata?';

  @override
  String get vaultForgotBody =>
      'Senza la frase segreta non è possibile aprire i dati. Vuoi cancellarli e ricominciare con una nuova frase? Potrai comunque importare un backup in seguito.';

  @override
  String circleNextReminder(String time) {
    return 'Prossimo promemoria di pagamento tra: $time';
  }

  @override
  String countdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String countdownHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String countdownMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String countdownSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondi',
      one: '1 secondo',
    );
    return '$_temp0';
  }

  @override
  String get countdownSeparator => ', ';

  @override
  String nextReminderIn(String time) {
    return 'Prossimo promemoria tra: $time';
  }

  @override
  String get deleteTransferTitle => 'Eliminare questo trasferimento?';

  @override
  String get showOlderEntries => 'Mostra movimenti precedenti';

  @override
  String get recurringViewItems => 'Elementi';

  @override
  String get recurringViewCalendar => 'Calendario';

  @override
  String get stillComingIn => 'Entrate previste';

  @override
  String get stillGoingOut => 'Uscite previste';

  @override
  String get calendarOverdue => 'Scaduto';

  @override
  String calendarOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scaduti · $count elementi',
      one: 'Scaduto · 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get calendarPaid => 'Pagato';

  @override
  String get calendarReceived => 'Ricevuto';

  @override
  String get calendarNothingDue => 'Nessuna scadenza in questo giorno';

  @override
  String calendarDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi in scadenza',
      one: '1 elemento in scadenza',
      zero: 'nessuna scadenza',
    );
    return '$_temp0';
  }

  @override
  String calendarToday(String date) {
    return 'Oggi · $date';
  }

  @override
  String get appearance => 'Aspetto';

  @override
  String get appStyle => 'Stile dell’app';

  @override
  String get themeOnlyPlain =>
      'I temi chiaro e scuro si applicano allo stile Semplice';

  @override
  String get styleTitle => 'Scegli uno stile';

  @override
  String get styleBody => 'Toccane uno per vederlo in questa pagina.';

  @override
  String get styleLaterHint =>
      'Puoi cambiarlo in qualsiasi momento da Impostazioni → Aspetto.';

  @override
  String get parentCategoryOptional => 'Categoria principale (facoltativa)';

  @override
  String get noParentCategory => 'Nessuna: categoria di primo livello';

  @override
  String get hasSubcategoriesHint =>
      'Contiene sottocategorie, quindi non può esserlo a sua volta.';

  @override
  String subcategoryOf(String name) {
    return 'In $name';
  }

  @override
  String allOfCategory(String name) {
    return 'Tutto $name';
  }

  @override
  String deleteSubcategoryBody(String parent) {
    return 'Le sue transazioni e gli elementi ricorrenti passeranno a $parent. Verrà rimossa dai budget e i budget senza categorie verranno eliminati. L’operazione è irreversibile.';
  }

  @override
  String get deleteParentCategoryBody =>
      'Le sue sottocategorie diventeranno categorie di primo livello. Le transazioni associate resteranno senza categoria. Verrà rimossa dai budget e i budget senza categorie verranno eliminati. L’operazione è irreversibile.';

  @override
  String get csvProblemParent =>
      'La categoria principale deve essere dello stesso tipo: può essere già presente o aggiunta da questo file.';

  @override
  String get csvRuleParent =>
      'parent: facoltativo, nome della categoria principale dello stesso tipo a cui appartiene questa categoria.';

  @override
  String get catFuel => 'Carburante';

  @override
  String get catTaxi => 'Taxi';

  @override
  String get catParking => 'Parcheggio';

  @override
  String get catCarMaintenance => 'Manutenzione auto';

  @override
  String get catRent => 'Affitto';

  @override
  String get catHomeMaintenance => 'Manutenzione casa';

  @override
  String get catElectricity => 'Elettricità';

  @override
  String get catWater => 'Acqua';

  @override
  String get catInternet => 'Internet';

  @override
  String get catPhone => 'Telefono';

  @override
  String get catDoctor => 'Medico';

  @override
  String get catPharmacy => 'Farmacia';

  @override
  String get catClothes => 'Abbigliamento';

  @override
  String get catElectronics => 'Elettronica';

  @override
  String get catBonus => 'Premio';

  @override
  String get csvIncludeTransfers => 'Includi trasferimenti tra conti';

  @override
  String get csvIncludeTransfersHint =>
      'Ogni trasferimento è una riga da account a to_account, così i saldi dei conti tornano nel foglio di calcolo.';

  @override
  String get csvRuleTransfer =>
      'Un trasferimento sposta denaro da account a to_account: devono essere due tuoi conti diversi. category e merchant vengono ignorati e description contiene la nota.';

  @override
  String get csvProblemAccounts =>
      'Un trasferimento richiede due conti diversi già presenti, in account e to_account.';

  @override
  String get csvSumTransfers => 'Trasferimenti aggiunti';

  @override
  String get budgetNameOptional => 'Nome (facoltativo)';

  @override
  String get budgetAllCategories => 'Tutte le categorie';

  @override
  String get budgetAllCategoriesHint =>
      'Seleziona tutte le categorie attuali. Quelle aggiunte in seguito non saranno incluse.';

  @override
  String get chooseCategories => 'Scegli almeno una categoria';

  @override
  String budgetCategoriesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get categoryInBudgetTitle => 'Impossibile cambiare il tipo';

  @override
  String categoryInBudgetBody(String category, String budget) {
    return 'Stai usando $category nel budget \"$budget\". Rimuovila prima da quel budget.';
  }

  @override
  String get gotIt => 'Ho capito';

  @override
  String drillMore(String count) {
    return 'Altri $count';
  }

  @override
  String drillEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti',
      one: '1 movimento',
    );
    return '$_temp0';
  }

  @override
  String drillCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String drillShareOfSpending(int percent, String month) {
    return '$percent% delle spese di $month';
  }

  @override
  String drillShareOfIncome(int percent, String month) {
    return '$percent% delle entrate di $month';
  }

  @override
  String drillNoSubcategory(String category) {
    return '$category, nessuna sottocategoria';
  }

  @override
  String get drillAll => 'Tutti';

  @override
  String drillMovedTo(String category) {
    return 'Spostato in $category';
  }

  @override
  String get dateRangeToday => 'Oggi';

  @override
  String get dateLast7Days => 'Ultimi 7 giorni';

  @override
  String get dateThisMonth => 'Questo mese';

  @override
  String get dateLastMonth => 'Mese scorso';

  @override
  String get dateLast30Days => 'Ultimi 30 giorni';

  @override
  String get dateThisYear => 'Quest’anno';

  @override
  String get dateCustomRange => 'Intervallo personalizzato…';

  @override
  String daySpent(String amount) {
    return 'Spesi $amount';
  }

  @override
  String dayReceived(String amount) {
    return 'Ricevuti $amount';
  }

  @override
  String get clearDate => 'Cancella data';

  @override
  String get autoAdd => 'Aggiungi automaticamente';

  @override
  String get autoAddHint =>
      'A ogni scadenza, all’ora prevista, viene aggiunto ad Attività. Le date precedenti all’attivazione sono escluse.';

  @override
  String get autoAddShort => 'Automatico';

  @override
  String filledCategoryMerchant(String name) {
    return 'Categoria ed esercente dall’ultimo movimento «$name»';
  }

  @override
  String filledCategory(String name) {
    return 'Categoria dall’ultimo movimento «$name»';
  }

  @override
  String filledMerchant(String name) {
    return 'Esercente dall’ultimo movimento «$name»';
  }

  @override
  String get clearSuggestion => 'Cancella i dati suggeriti';

  @override
  String get clearMerchant => 'Cancella esercente';

  @override
  String get chartBudgetVsSpending => 'Budget e spese';

  @override
  String get budgetsAll => 'Tutti i budget';

  @override
  String get budgetChartSpent => 'Speso';

  @override
  String get budgetChartOver => 'Oltre il limite';

  @override
  String get budgetChartLimit => 'Limite del mese';

  @override
  String get seeEntries => 'Vedi movimenti';

  @override
  String budgetMonthSoFar(String month) {
    return '$month, finora';
  }

  @override
  String budgetSpent(String spent) {
    return 'Spesi $spent';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Spesi $spent su $limit';
  }

  @override
  String get budgetNoLimit => 'Nessun budget questo mese';

  @override
  String budgetStarted(String name, String month) {
    return '$name è iniziato a $month.';
  }

  @override
  String budgetLimitThen(String then, String now) {
    return 'Limite di allora: $then. Oggi: $now.';
  }

  @override
  String budgetPerMonth(String amount) {
    return '$amount al mese';
  }

  @override
  String budgetPerWeek(String amount) {
    return '$amount a settimana';
  }

  @override
  String budgetLimitChangeHint(String month, String amount) {
    return 'Il nuovo limite vale da $month. Per i mesi precedenti resta $amount.';
  }

  @override
  String budgetOfLimit(String amount) {
    return 'su $amount';
  }

  @override
  String budgetWeeklyPerDay(String amount, int days) {
    return '$amount a settimana × $days giorni';
  }

  @override
  String get budgetWeeklyAll =>
      'I limiti settimanali sono conteggiati per ogni giorno del mese.';
}
