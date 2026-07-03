# Contracte API Odoo per a Joc Lector

La Flutter app funciona en mode local si `JOC_API_BASE_URL` no està definit.
Quan està configurat, Odoo actua com a font de veritat i la sincronització és
best effort: primer es guarda localment i després es puja al backend.

## Principis de dades

- El passaport lector és personal i històric.
- La participació en classe, centre i curs és contextual.
- Un canvi de codi de classe no ha de crear un passaport nou ni perdre lectures.
- Les ressenyes públiques només poden eixir si estan validades i
  `visiblePublicament` és `true`.
- El correu temporal de recuperació s'envia a Odoo però no s'ha de persistir.
- `publicRankingEnabled` només activa rànquings públics agregats de centre.
- Els rànquings públics no poden exposar noms d'alumnes.

## Estat

`POST /joc_lector/api/health`

Resposta mínima esperada: `{ "ok": true }`.

## Accés alumne

`POST /joc_lector/api/alumne/entrar_classe`

```json
{
  "codi_classe": "2ESOA-26",
  "app_uid": "app_123",
  "nom_visible": "Opcional"
}
```

Resposta:

```json
{
  "token": "token_alumne",
  "classe": {
    "nom": "2n ESO A",
    "curs": "2026-2027",
    "codi": "2ESOA-26",
    "centreId": "3",
    "docentId": "12",
    "alumnes": []
  },
  "alumne": {
    "ordre": 2,
    "idLlista": "A02",
    "animal": "Oroneta",
    "codiAcces": "ORONETA-02-RQ",
    "actiu": true
  },
  "centre": {},
  "config": {},
  "lectures": [],
  "passaportHistoric": []
}
```

`lectures` són les lectures visibles en la classe/curs actual.  
`passaportHistoric` és el passaport personal recuperable, sense donar al
professor nou visibilitat de tot l'històric.

## Creació de classes i codis

Quan el professorat cree una classe, el servidor ha de ser la font de veritat
per evitar duplicats encara que dos clients creen alhora.

`POST /joc_lector/api/docent/classes`

Entrada mínima:

```json
{
  "token_docent": "token_docent",
  "centre_id": "3",
  "nom": "Club lector 2nFPB",
  "curs_grup": "2FPB Informàtica",
  "nombre_alumnes": 10
}
```

Comportament esperat del servidor:

- Aplicar límits amb validacions també en `create` i `write`, no només en l'API:
  màxim 40 alumnes actius per classe, 10 classes actives per professor i 150
  professors actius per centre.
- Si se supera un límit, retornar HTTP 409 amb un `error.code` estable, per
  exemple `class_ratio_too_large`, `teacher_class_limit_reached` o
  `centre_teacher_limit_reached`, i un missatge llegible.
- Normalitzar `nom` i `curs_grup` en claus sense accents, majúscules i sense
  signes.
- Tindre una restricció única transaccional per centre, nom normalitzat i grup
  normalitzat, o equivalent.
- Si ja existeix una classe amb el mateix nom i grup, generar una denominació
  alternativa basada en el nom, per exemple `Club lector 2nFPB CLU7K`, i tornar
  eixe nom real a l'app.
- Generar `codi_classe` i `codi_acces` d'alumnat al servidor, comprovant
  unicitat amb índexs únics.
- Crear els alumnes amb identificadors pseudònims (`id01`, `id02`, etc.) i codis
  individuals.
- Enviar al correu del professorat un document imprimible amb etiquetes
  retallables de 60 x 20 mm, una per alumne, amb usuari i codi d'accés.

Resposta esperada:

```json
{
  "classe": {
    "nom": "Club lector 2nFPB CLU7K",
    "curs": "2FPB Informàtica",
    "codi": "A7K2QP",
    "centreId": "3",
    "docentId": "12",
    "alumnes": [
      {
        "ordre": 1,
        "idLlista": "id01",
        "animal": "Oroneta",
        "codiAcces": "ORONETA-01-RQ",
        "actiu": true
      }
    ]
  },
  "email_codis_enviat": true
}
```

Per reenviar les credencials imprimibles del grup:

`POST /joc_lector/api/professor/classe/credencials/reenviar`

Entrada:

```json
{
  "classe_id": "24",
  "codi_classe": "A7K2QP"
}
```

El professor s'ha d'autenticar amb el token docent. El servidor ha de comprovar
que la classe pertany a eixe professor o que el professor té permisos sobre el
centre. La resposta esperada és:

```json
{
  "ok": true,
  "email_codis_enviat": true
}
```

## Sincronització alumne

`POST /joc_lector/api/sync/lectures`

```json
{
  "token": "token_alumne",
  "app_uid": "app_123",
  "lectures": [
    {
      "client_uid": "local-1",
      "server_id": "",
      "llibre_id": "cat_123",
      "isbn": "978...",
      "titol": "Wonder",
      "autor": "R. J. Palacio",
      "estat": "llegit",
      "data_inici": "2026-06-01",
      "data_fi": "2026-06-12",
      "valoracio": 5,
      "ressenya": "Text de l'alumne",
      "evidencia": {},
      "visible_publicament": true,
      "estat_validacio": "pendent"
    }
  ]
}
```

Resposta esperada:

```json
{
  "lectures_sincronitzades": []
}
```

Odoo ha de validar estats, persistir lectures, conservar l'històric personal i
mantindre separada la participació contextual de classe/curs.

## Passaport, catàleg i posició

`GET o POST /joc_lector/api/alumne/passaport`

Entrada: `token` i `app_uid`. Resposta: llista de lectures del passaport.

`GET o POST /joc_lector/api/cataleg`

Resposta: `{ "cataleg": [] }` o `{ "llibres": [] }`.

`GET o POST /joc_lector/api/alumne/ranking/meu`

```json
{
  "punts_totals": 120,
  "posicio_classe": 5,
  "total_classe": 24,
  "posicio_centre": 18,
  "total_centre": 210,
  "posicio_global": 143,
  "total_global": 2450
}
```

No ha d'incloure noms d'altres alumnes ni posicions concretes d'altres alumnes.
