from pathlib import Path
import json
p=Path(__file__).resolve().parents[1]
rows='''Sweet Factory|Sweet Factory|Sweet Factory|Sweet Factory
Berry jelly|Gelée de fruits rouges|Caramelo de frutos rojos|Gelatina ai frutti rossi
Peach drop|Bonbon pêche|Caramelo de melocotón|Caramella alla pesca
Cloud meringue|Meringue nuage|Merengue nube|Meringa nuvola
Rose macaron|Macaron à la rose|Macaron de rosa|Macaron alla rosa
Cocoa truffle|Truffe au cacao|Trufa de cacao|Tartufo al cacao
Vanilla cupcake|Cupcake vanille|Magdalena de vainilla|Cupcake alla vaniglia
Rainbow cake|Gâteau arc-en-ciel|Pastel arcoíris|Torta arcobaleno
Celebration tart|Tarte de fête|Tarta de fiesta|Crostata delle feste
A little sweetness, always growing|Une douceur qui grandit chaque jour|Un poco de dulzura que sigue creciendo|Un po’ di dolcezza che continua a crescere
Workshop|Atelier|Taller|Laboratorio
Upgrades|Améliorations|Mejoras|Miglioramenti
Orders|Commandes|Pedidos|Ordini
Recipes|Recettes|Recetas|Ricette
Build your sweetest production line|Créez votre chaîne la plus gourmande|Crea tu línea más dulce|Crea la tua linea più dolce
Made with care. Delivered with a smile.|Préparé avec soin, livré avec le sourire.|Hecho con cariño. Entregado con una sonrisa.|Preparato con cura, consegnato con un sorriso.
Recipe chest|Coffret de recettes|Cofre de recetas|Scrigno delle ricette
Merge two sweets. Discover something new.|Fusionnez deux douceurs, découvrez une recette.|Fusiona dos dulces y descubre algo nuevo.|Unisci due dolci e scopri qualcosa di nuovo.
Settings|Réglages|Ajustes|Impostazioni
Close|Fermer|Cerrar|Chiudi
Choose a recipe|Choisir une recette|Elegir receta|Scegli una ricetta
Make|Préparer|Preparar|Prepara
Save notice|État de sauvegarde|Aviso de guardado|Avviso salvataggio
OK|OK|Aceptar|OK
Factory coins|Pièces de l’atelier|Monedas de fábrica|Monete della fabbrica
Coins / minute|Pièces / minute|Monedas / minuto|Monete / minuto
THE CANDY FLOOR|L’ATELIER DES DOUCEURS|EL TALLER DE DULCES|IL REPARTO DEI DOLCI
Running|En marche|En marcha|In funzione
Your candy conveyor is running|Votre convoyeur de douceurs est en marche|Tu cinta de dulces está en marcha|Il tuo nastro dei dolci è in funzione
Good things take a little time.|Les bonnes choses prennent du temps.|Las cosas buenas requieren tiempo.|Le cose buone richiedono tempo.
Your factory keeps working while you’re away.|Votre atelier travaille en votre absence.|Tu fábrica trabaja mientras estás fuera.|La fabbrica lavora anche quando sei via.
While you were away|Pendant votre absence|Mientras estabas fuera|Mentre eri via
factory coins|pièces de l’atelier|monedas de fábrica|monete della fabbrica
Lovely!|Super !|¡Genial!|Fantastico!
Production lines|Chaînes de production|Líneas de producción|Linee di produzione
How to play|Comment jouer|Cómo jugar|Come si gioca
On the shelf|En réserve|En el estante|Sullo scaffale
Merge sweets|Fusionner|Fusionar dulces|Unisci dolci
Factory coins stay in this game and are used for upgrades and decorations.|Les pièces restent dans le jeu et servent aux améliorations et aux décorations.|Las monedas solo se usan en el juego para mejoras y decoraciones.|Le monete restano nel gioco e servono per miglioramenti e decorazioni.
Line|Chaîne|Línea|Linea
Mixing|Mélange|Mezclando|Impasto
Baking|Cuisson|Horneando|Cottura
Cooling|Refroidissement|Enfriando|Raffreddamento
Change recipe|Changer de recette|Cambiar receta|Cambia ricetta
A small idea. A sweeter factory.|Une petite idée, un atelier plus gourmand.|Una pequeña idea. Una fábrica más dulce.|Una piccola idea. Una fabbrica più dolce.
Whisk & wonder|Fouet merveilleux|Batidor mágico|Frusta delle meraviglie
Faster cycles on every line|Des cycles plus rapides sur chaque chaîne|Ciclos más rápidos en cada línea|Cicli più rapidi su ogni linea
Room to grow|Place à la croissance|Espacio para crecer|Spazio per crescere
Add another independent conveyor|Ajoutez un convoyeur indépendant|Añade otra cinta independiente|Aggiungi un nastro indipendente
Pack with care|Emballage soigné|Empaque cuidado|Confeziona con cura
Shorter packing times for new orders|Emballage plus rapide des nouvelles commandes|Empaque más rápido para nuevos pedidos|Tempi più brevi per i nuovi ordini
Discover recipes by merging two matching sweets in the recipe chest.|Découvrez des recettes en fusionnant deux douceurs identiques dans le coffret.|Descubre recetas fusionando dos dulces iguales en el cofre.|Scopri ricette unendo due dolci uguali nello scrigno.
Dress your workshop|Décorez votre atelier|Decora tu taller|Decora il laboratorio
Rose studio|Atelier rose|Estudio rosa|Studio rosa
Lilac studio|Atelier lilas|Estudio lila|Studio lilla
Mint studio|Atelier menthe|Estudio menta|Studio menta
Owned|Acquis|En propiedad|Acquistato
coins|pièces|monedas|monete
Selected|Choisi|Seleccionado|Selezionato
Choose|Choisir|Elegir|Scegli
Level|Niveau|Nivel|Livello
Fully upgraded|Tout amélioré|Mejoras completas|Miglioramenti completi
Upgrade|Améliorer|Mejorar|Migliora
Delivered|Livré|Entregados|Consegnati
Ready|Prêt|Listos|Pronti
Order type|Type de commande|Tipo de pedido|Tipo di ordine
All shops|Boutiques|Tiendas|Negozi
Daily orders|Commandes du jour|Pedidos diarios|Ordini giornalieri
Packing queue|File d’emballage|Cola de empaque|Coda di confezionamento
Pack sweets from your shelf. Deliver each parcel before its deadline.|Emballez les douceurs en réserve et livrez chaque colis avant l’échéance.|Empaca dulces del estante y entrega cada paquete antes del plazo.|Confeziona i dolci sullo scaffale e consegna i pacchi entro la scadenza.
The conveyor is quiet|Le convoyeur est au repos|La cinta está tranquila|Il nastro è a riposo
Pack an order from All shops to start your queue.|Emballez une commande depuis Boutiques pour commencer.|Empaca un pedido de Tiendas para iniciar la cola.|Confeziona un ordine da Negozi per avviare la coda.
Daily orders refresh at midnight UTC. Expired parcels return their sweets to your shelf.|Les commandes du jour changent à minuit UTC. Les colis expirés rendent les douceurs à votre réserve.|Los pedidos diarios se renuevan a medianoche UTC. Los paquetes vencidos devuelven los dulces al estante.|Gli ordini giornalieri cambiano a mezzanotte UTC. I pacchi scaduti restituiscono i dolci allo scaffale.
Corner café|Café du coin|Café de la esquina|Caffè all’angolo
Little market|Petit marché|Pequeño mercado|Piccolo mercato
Garden bakery|Boulangerie du jardin|Panadería del jardín|Forno del giardino
Cloud shop|Boutique nuage|Tienda nube|Negozio nuvola
Daily order|Commande du jour|Pedido diario|Ordine giornaliero
sweets|douceurs|dulces|dolci
Queued|En attente|En cola|In coda
Packing|Emballage|Empacando|Confezionamento
Ready in|Prêt dans|Listo en|Pronto tra
Deliver order|Livrer|Entregar pedido|Consegna ordine
Deadline passed|Échéance dépassée|Plazo vencido|Scadenza superata
On shelf|En réserve|En estante|Sullo scaffale
Pack order|Emballer|Empacar pedido|Confeziona ordine
Deadline|Échéance|Plazo|Scadenza
Recipes discovered|Recettes découvertes|Recetas descubiertas|Ricette scoperte
Two of a kind make the next sweet.|Deux douceurs identiques créent la suivante.|Dos iguales crean el siguiente dulce.|Due dolci uguali creano il successivo.
A sweet discovery awaits|Une découverte gourmande vous attend|Te espera un dulce descubrimiento|Ti aspetta una dolce scoperta
coins / cycle|pièces / cycle|monedas / ciclo|monete / ciclo
Merge 2|Fusionner 2|Fusionar 2|Unisci 2
Your collection is complete!|Votre collection est complète !|¡Tu colección está completa!|La tua collezione è completa!
Merge the previous recipe to unlock this conveyor recipe.|Fusionnez la recette précédente pour débloquer celle-ci.|Fusiona la receta anterior para desbloquear esta receta de producción.|Unisci la ricetta precedente per sbloccare questa ricetta sul nastro.
Sweet Week|Semaine gourmande|Semana dulce|Settimana dolce
Now open|En cours|En curso|In corso
Next month|Le mois prochain|El próximo mes|Il prossimo mese
A fresh collection challenge on days 1–7 of each month (UTC).|Un nouveau défi de collection du 1er au 7 de chaque mois (UTC).|Un nuevo reto de colección del 1 al 7 de cada mes (UTC).|Una nuova sfida di collezione dall’1 al 7 di ogni mese (UTC).
Make 120 sweets|Préparer 120 douceurs|Preparar 120 dulces|Prepara 120 dolci
Deliver 3 orders|Livrer 3 commandes|Entregar 3 pedidos|Consegna 3 ordini
Challenge completed|Défi terminé|Reto completado|Sfida completata
Collect 500 coins|Récupérer 500 pièces|Recoger 500 monedas|Raccogli 500 monete
Begins|Début|Comienza|Inizio
Reminders|Rappels|Recordatorios|Promemoria
Get a gentle reminder when a parcel is ready and when Sweet Week begins.|Recevez un rappel lorsqu’un colis est prêt et au début de la Semaine gourmande.|Recibe un aviso cuando un paquete esté listo y al empezar la Semana dulce.|Ricevi un promemoria quando un pacco è pronto e all’inizio della Settimana dolce.
Local reminders|Rappels locaux|Recordatorios locales|Promemoria locali
Reminders are on|Les rappels sont activés|Recordatorios activados|Promemoria attivi
Reminders are off|Les rappels sont désactivés|Recordatorios desactivados|Promemoria disattivati
Reminders are disabled in Settings|Les rappels sont bloqués dans Réglages|Los recordatorios están bloqueados en Ajustes|I promemoria sono bloccati nelle Impostazioni
Open Settings|Ouvrir Réglages|Abrir Ajustes|Apri Impostazioni
Your save|Votre sauvegarde|Tu partida|Il tuo salvataggio
Sync with iCloud|Synchroniser avec iCloud|Sincronizar con iCloud|Sincronizza con iCloud
Stored on this device|Enregistré sur cet appareil|Guardado en este dispositivo|Salvato su questo dispositivo
Sync now|Synchroniser|Sincronizar ahora|Sincronizza ora
When two devices have changed, you choose which save to keep. The previous local save is backed up.|Si deux appareils ont changé, vous choisissez la sauvegarde à conserver. La sauvegarde locale précédente est gardée en copie.|Si dos dispositivos cambian, eliges qué partida conservar. Se guarda una copia local anterior.|Se due dispositivi cambiano, scegli quale salvataggio conservare. Viene tenuta una copia locale precedente.
About your factory|À propos de l’atelier|Sobre tu fábrica|Informazioni sulla fabbrica
Fully offline. No ads, purchases, accounts or tracking. iCloud is optional and uses your private Apple storage.|Entièrement hors ligne. Sans publicité, achats, comptes ni suivi. iCloud est facultatif et utilise votre stockage Apple privé.|Totalmente sin conexión. Sin anuncios, compras, cuentas ni rastreo. iCloud es opcional y usa tu almacenamiento privado de Apple.|Completamente offline. Senza pubblicità, acquisti, account o tracciamento. iCloud è facoltativo e usa il tuo spazio privato Apple.
Production uses your device clock. Moving the clock backward pauses progress until time catches up.|La production utilise l’horloge de l’appareil. Reculer l’heure suspend la progression jusqu’au rattrapage.|La producción usa el reloj del dispositivo. Atrasarlo pausa el progreso hasta recuperar la hora.|La produzione usa l’orologio del dispositivo. Spostarlo indietro sospende i progressi finché l’ora non viene recuperata.
Done|Terminé|Listo|Fine
Your first little factory|Votre premier petit atelier|Tu primera pequeña fábrica|La tua prima piccola fabbrica
Bake while you’re away|Préparer en votre absence|Hornea mientras estás fuera|Produci mentre sei via
Every line mixes, bakes and cools sweets automatically. Coins grow by the production rate and elapsed device time.|Chaque chaîne mélange, cuit et refroidit les douceurs automatiquement. Les pièces s’accumulent selon le rythme de production et le temps écoulé.|Cada línea mezcla, hornea y enfría dulces automáticamente. Las monedas crecen según el ritmo de producción y el tiempo transcurrido.|Ogni linea impasta, cuoce e raffredda i dolci automaticamente. Le monete crescono in base al ritmo di produzione e al tempo trascorso.
Merge to discover|Fusionner pour découvrir|Fusiona para descubrir|Unisci per scoprire
Use two matching sweets to make one of the next recipe. A discovered recipe can be assigned to any line.|Utilisez deux douceurs identiques pour créer la suivante. Chaque recette découverte peut être attribuée à une chaîne.|Usa dos dulces iguales para crear uno de la siguiente receta. Puedes asignar cada receta descubierta a cualquier línea.|Usa due dolci uguali per creare quello successivo. Ogni ricetta scoperta può essere assegnata a qualsiasi linea.
Pack, then deliver|Emballer, puis livrer|Empaca y entrega|Confeziona e consegna
Orders use sweets from your shelf. One packing queue serves every shop. Return before the deadline to deliver ready parcels and collect coins.|Les commandes utilisent votre réserve. Une seule file d’emballage dessert les boutiques. Revenez avant l’échéance pour livrer et recevoir les pièces.|Los pedidos usan dulces del estante. Una sola cola de empaque sirve a todas las tiendas. Vuelve antes del plazo para entregar y recibir monedas.|Gli ordini usano i dolci sullo scaffale. Un’unica coda serve tutti i negozi. Torna entro la scadenza per consegnare e ricevere monete.
Grow at your pace|Grandir à votre rythme|Crece a tu ritmo|Cresci al tuo ritmo
Spend factory coins on faster tools, extra lines and decorations. All features are free and work offline.|Utilisez les pièces pour des outils plus rapides, des chaînes et des décorations. Tout est gratuit et fonctionne hors ligne.|Usa monedas para herramientas más rápidas, líneas y decoraciones. Todo es gratis y funciona sin conexión.|Usa le monete per strumenti più rapidi, linee e decorazioni. Tutto è gratuito e funziona offline.
Choose your factory|Choisissez votre atelier|Elige tu fábrica|Scegli la tua fabbrica
Both devices have made changes. Choose the factory you want to continue. Coins and stock are not added together.|Les deux appareils ont changé. Choisissez l’atelier à continuer. Les pièces et les réserves ne sont pas additionnées.|Ambos dispositivos tienen cambios. Elige la fábrica con la que continuar. Las monedas y las existencias no se suman.|Entrambi i dispositivi hanno modifiche. Scegli la fabbrica da continuare. Monete e scorte non vengono sommate.
This device|Cet appareil|Este dispositivo|Questo dispositivo
Keep this device|Garder cet appareil|Conservar este dispositivo|Mantieni questo dispositivo
Use iCloud save|Utiliser iCloud|Usar partida de iCloud|Usa salvataggio iCloud
An order is ready|Une commande est prête|Un pedido está listo|Un ordine è pronto
Your sweets are packed. Open the factory to deliver them before the deadline.|Vos douceurs sont emballées. Ouvrez l’atelier pour les livrer à temps.|Tus dulces están empacados. Abre la fábrica para entregarlos a tiempo.|I dolci sono confezionati. Apri la fabbrica per consegnarli in tempo.
A new Sweet Week begins|Une Semaine gourmande commence|Comienza una nueva Semana dulce|Inizia una nuova Settimana dolce
Visit your factory for this month’s collection challenge.|Visitez l’atelier pour le défi de collection du mois.|Visita tu fábrica para el reto de colección del mes.|Visita la fabbrica per la sfida di collezione del mese.
iCloud requires a signed device build|iCloud nécessite une version signée sur appareil|iCloud requiere una versión firmada en un dispositivo|iCloud richiede una versione firmata su dispositivo
Sign in to iCloud to sync|Connectez-vous à iCloud pour synchroniser|Inicia sesión en iCloud para sincronizar|Accedi a iCloud per sincronizzare
Syncing…|Synchronisation…|Sincronizando…|Sincronizzazione…
Choose a save to continue|Choisissez une sauvegarde|Elige una partida para continuar|Scegli un salvataggio per continuare
Synced with iCloud|Synchronisé avec iCloud|Sincronizado con iCloud|Sincronizzato con iCloud
Sync paused. Try again later.|Synchronisation en pause. Réessayez plus tard.|Sincronización pausada. Inténtalo más tarde.|Sincronizzazione sospesa. Riprova più tardi.
iCloud unavailable. Your local save is safe.|iCloud indisponible. Votre sauvegarde locale est conservée.|iCloud no disponible. Tu partida local está a salvo.|iCloud non disponibile. Il salvataggio locale è al sicuro.
The last save could not be read. A backup was restored when available.|La dernière sauvegarde était illisible. Une copie a été restaurée si disponible.|No se pudo leer la última partida. Se restauró una copia si estaba disponible.|L’ultimo salvataggio era illeggibile. È stata ripristinata una copia se disponibile.
The save could not be written. Free device storage and try again.|Impossible d’enregistrer. Libérez de l’espace et réessayez.|No se pudo guardar. Libera espacio y vuelve a intentarlo.|Impossibile salvare. Libera spazio e riprova.
Open your factory to begin|Ouvrez l’atelier pour commencer|Abre tu fábrica para empezar|Apri la fabbrica per iniziare
orders ready|commandes prêtes|pedidos listos|ordini pronti
Order ready|Commande prête|Pedido listo|Ordine pronto
Packing order|Emballage en cours|Empacando pedido|Ordine in confezionamento
Pack an order in your factory|Emballez une commande à l’atelier|Empaca un pedido en tu fábrica|Confeziona un ordine in fabbrica
Open to deliver|Ouvrir pour livrer|Abre para entregar|Apri per consegnare
On the board|Au tableau|En el tablón|In bacheca
Next upgrade|Prochaine amélioration|Próxima mejora|Prossimo miglioramento
Your factory, ready at a glance.|Votre atelier en un coup d’œil.|Tu fábrica de un vistazo.|La tua fabbrica a colpo d’occhio.
Reminders could not be scheduled. Try again.|Impossible de planifier les rappels. Réessayez.|No se pudieron programar los avisos. Inténtalo de nuevo.|Impossibile programmare i promemoria. Riprova.
Device time is earlier than your save. Progress resumes when the clock catches up.|L’heure de l’appareil précède la sauvegarde. La progression reprendra quand l’heure sera rattrapée.|La hora del dispositivo es anterior a tu partida. El progreso se reanudará al recuperar la hora.|L’ora del dispositivo precede il salvataggio. I progressi riprenderanno quando l’ora sarà recuperata.
The packing queue cannot meet this deadline.|La file d’emballage ne permet pas de respecter cette échéance.|La cola de empaque no puede cumplir este plazo.|La coda di confezionamento non può rispettare questa scadenza.
Continue offline|Continuer hors ligne|Continuar sin conexión|Continua offline
order ready|commande prête|pedido listo|ordine pronto
Factory Glance|Aperçu de l’atelier|Vista de la fábrica|La fabbrica in breve'''
strings={}
for row in rows.splitlines():
 parts=row.split('|'); assert len(parts)==4,parts
 strings[parts[0]]={'localizations':{lang:{'stringUnit':{'state':'translated','value':v}} for lang,v in zip(['en','fr','es','it'],parts)}}
(p/'Resources/Localizable.xcstrings').write_text(json.dumps({'sourceLanguage':'en','strings':strings,'version':'1.0'},ensure_ascii=False,indent=2)+'\n')
(p/'Resources/InfoPlist.xcstrings').write_text(json.dumps({'sourceLanguage':'en','strings':{'CFBundleDisplayName':{'localizations':{lang:{'stringUnit':{'state':'translated','value':'Sweet Factory'}} for lang in ['en','fr','es','it']}}},'version':'1.0'},ensure_ascii=False,indent=2)+'\n')
print(len(strings),'localized strings in EN, FR, ES, IT')
