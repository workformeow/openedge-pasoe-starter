# OpenEdge PASOE Starter

REST API starter บน Progress OpenEdge (PASOE + WebHandler) ที่ยกโครงมาจาก
[node-express-ts-starter](https://github.com/workformeow/node-express-ts-starter):
feature-based structure, controller → service → repository (port/adapter),
error handler กลาง, response รูปแบบเดียวกันทุก endpoint และ OpenAPI docs

**Stack:** OpenEdge 12.x · PASOE (WebHandler) · OpenEdge RDBMS · ABLUnit · Scalar

> ⚠️ โค้ดชุดนี้เขียนขึ้นโดยยังไม่ได้ compile บน OpenEdge จริง ดูหัวข้อ
> [สิ่งที่ควรเช็กก่อน](#สิ่งที่ควรเช็กก่อน) ถ้าเจอ compile error

## API

| Method   | Path                 | Success | Errors                    |
| -------- | -------------------- | ------- | ------------------------- |
| `GET`    | `/health`            | 200     | —                         |
| `GET`    | `/todos`             | 200     | —                         |
| `POST`   | `/todos`             | 201     | 400 body, 409 duplicate, 422 blank |
| `GET`    | `/todos/{id}`        | 200     | 404, 422 id is not a UUID |
| `PATCH`  | `/todos/{id}/toggle` | 200     | 404, 422 id is not a UUID |
| `DELETE` | `/todos/{id}`        | 200     | 404, 422 id is not a UUID |

Base URL: `http://localhost:8810/web`
ทุก response เป็น `{ "message": "...", "timestamp": "ISO-8601", "data": … }`
(error มี `code` เพิ่มเมื่อมี)

## Getting Started

ต้องมี OpenEdge 12.x (trial หรือ OEDK) ที่ลง PASOE + RDBMS + 4GL Development
และรันทุกคำสั่งใน **PROENV**

### 1. สร้างและ start database

```bash
db\create-db.bat          # Windows
./db/create-db.sh         # Linux
```

ได้ DB ชื่อ `app` (ตาราง `Todo` จาก `db/schema.df`) รันที่ port `20000`

### 2. สร้าง PASOE instance

```bash
pasman create -Z dev -p 8810 -P 8811 -s 8812 C:\work\oepas1
```

(ถ้า syntax ไม่ตรงกับเวอร์ชันที่ลง ดู `pasman create -help`)

### 3. ตั้งค่า instance

เปิด `C:\work\oepas1\conf\openedge.properties` แล้ว merge ค่าจาก
[`conf/openedge.properties.snippet`](./conf/openedge.properties.snippet):

- `[AppServer.Agent.oepas1]` → เพิ่ม path ของ `src/` ไว้**หน้าสุด**ของ `PROPATH` เดิม และใส่ `-db app -H localhost -S 20000` ใน `agentStartupParam`
- `[oepas1.ROOT.WEB]` → `defaultHandler` + `handler1..4` (เทียบเท่า `routes.ts`)

### 4. Start แล้วลองยิง

```bash
pasman start -I oepas1
curl http://localhost:8810/web/health
curl -X POST http://localhost:8810/web/todos -H "Content-Type: application/json" -d "{\"title\":\"Learn OpenEdge\"}"
```

ใช้ [`requests.http`](./requests.http) กับ extension REST Client ใน VS Code ก็ได้

### 5. Docs

copy โฟลเดอร์ `static/docs/` ไปไว้ที่ `C:\work\oepas1\webapps\ROOT\static\docs\`
แล้วเปิด `http://localhost:8810/static/docs/` (Scalar อ่าน `openapi.yaml`)

## Tests

```bash
run-tests.bat             # Windows
./run-tests.sh            # Linux
```

ABLUnit ทดสอบ `TodoService` ด้วย `TodoRepositoryMemory` (temp-table)
จึง**ไม่ต้องมี DB และ PASOE** ผลอยู่ที่ `results/results.xml`
หรือรันจาก VS Code ผ่าน extension OpenEdge ABL (Riverside) ซึ่งอ่าน `openedge-project.json`

## Architecture

```text
 openedge.properties → Handler ──→ Service → ITodoRepository ←── TodoRepository (DB)
 (handlerN=)           (validate)   (rules,   (port)              TodoRepositoryMemory
                                    ApiError)                     (temp-table)
                 TodoModule wires them and picks the adapter
```

- Service รู้จักแค่ interface `ITodoRepository` เปลี่ยน storage = เพิ่ม adapter 1 class + แก้ 1 บรรทัดใน `TodoModule`
- Handler ทุกตัว inherit `BaseHandler` ซึ่ง override `HandleRequest()` แล้วครอบ `CATCH` ไว้
  - `ApiError` (และ subclass) → ส่ง status/message ของมันเอง
  - error อื่นทุกชนิด → log ข้อความจริงลง agent log แล้วตอบ 500 แบบ generic
- `src/features/todo/` คือ reference feature

## Project Structure

```text
src/                          ← PROPATH
  core/
    error/    ApiError · NotFoundError · ConflictError · ValidationError · BadRequestError
    http/     BaseHandler (response + error handler + request helpers) · NotFoundHandler
  features/
    health/   HealthHandler
    todo/     TodoHandler · TodoToggleHandler · TodoService · TodoModule
              ITodoRepository · TodoRepository · TodoRepositoryMemory
  shared/     HttpStatus
tests/        ABLUnit (features/todo/TodoServiceTest.cls) + ablunit.json
db/           schema.df · load-schema.p · create-db.bat/.sh
conf/         openedge.properties.snippet
static/docs/  openapi.yaml · index.html (Scalar)
```

## เทียบกับ Node starter

| Node starter | ที่นี่ |
|---|---|
| `routes.ts` | `handlerN=` ใน `openedge.properties` |
| `todo.controller.ts` | `TodoHandler.cls` / `TodoToggleHandler.cls` |
| `todo.service.ts` | `TodoService.cls` |
| `todo.repository.ts` | `ITodoRepository.cls` + `TodoRepository.cls` |
| `features/todo/index.ts` | `TodoModule.cls` |
| `AppError` | `ApiError` (ชื่อ `AppError` ชนกับ `Progress.Lang.AppError`) |
| `errorHandler` + `createResponse` | `BaseHandler.cls` |
| `not-found-handler.ts` | `NotFoundHandler.cls` (`defaultHandler`) |
| Zod (`todo.schema.ts`) | `ReadTitle()` / `GetUuidParam()` เขียนเช็กเอง |
| Winston | `LOG-MANAGER:WRITE-MESSAGE` → agent log ของ PASOE |
| Vitest | ABLUnit |
| SQLite in-memory | OpenEdge DB `app` (+ temp-table adapter สำหรับ test) |
| Scalar `/docs` | `static/docs/` |

## เพิ่ม feature ใหม่

1. สร้าง `src/features/<name>/` : `I<Name>Repository`, `<Name>Repository`, `<Name>Service`, `<Name>Module`, `<Name>Handler`
2. ถ้ามีตารางใหม่ เพิ่มใน `db/schema.df` (หรือทำ `.df` แยกแล้ว load)
3. ลงทะเบียน route ใน `openedge.properties` (template ที่เจาะจงกว่าไว้ก่อน)
4. เพิ่ม test ใน `tests/features/<name>/`
5. เพิ่ม path ใน `static/docs/openapi.yaml`

## สิ่งที่ควรเช็กก่อน

- **`BaseHandler:HandleRequest()` override**: ถ้า compile ไม่ผ่านเพราะ signature ไม่ตรงกับเวอร์ชันที่ลง
  ให้ลบ method นั้นออก แล้วย้าย `CATCH` ไปไว้ใน `HandleGet/Post/...` ของแต่ละ handler (หรือทำ helper กลาง)
- **`TodoRepository.cls` compile ต้องต่อ DB `app`** อยู่ (PDSOE/VS Code ใช้ connection ใน `openedge-project.json`)
- **PROPATH ของ test**: path ของ `ablunit.pl` / `OpenEdge.Core.pl` ใน `run-tests.*` อาจต่างกันในแต่ละเวอร์ชัน ให้เช็กใน `$DLC/tty`
- **401 ตอนยิง API**: เช็ก `conf/oeablSecurity.properties` ให้เป็น `client.login.model=anonymous` (dev instance มักตั้งไว้แล้ว)
- **class not found**: เช็กว่า PROPATH ของ agent มี path ของ `src/` จริง และชื่อ package ตรงกับ folder

## License

MIT
