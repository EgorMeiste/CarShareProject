# Описание базы данных

**СУБД:** Microsoft SQL Server  

База данных предназначена для хранения информации о пользователях, ролях, водительских удостоверениях, автопарке, историях аренд, обслуживании автомобилей и журнале безопасности.

---

## 1. Структура таблиц

### 1.1. Roles - Роли пользователей
Справочник ролей для разграничения прав доступа в системе.

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| RoleId | INT | PK, IDENTITY, NOT NULL | Уникальный идентификатор роли |
| RoleName | NVARCHAR(50) | NOT NULL, UNIQUE | Название роли (Клиент, Менеджер, Администратор) |

---

### 1.2. Users - Пользователи
Общая таблица для клиентов сервиса и сотрудников компании (менеджеров, администраторов).

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| UserId | INT | PK, IDENTITY, NOT NULL | Уникальный идентификатор пользователя |
| RoleId | INT | FK (Roles.RoleId), NOT NULL | Идентификатор назначенной роли |
| FullName | NVARCHAR(150) | NOT NULL | Фамилия, имя и отчество пользователя |
| Email | NVARCHAR(100) | NOT NULL, UNIQUE | Электронная почта |
| Phone | NVARCHAR(20) | NOT NULL | Контактный номер телефона |
| PasswordHash | NVARCHAR(256) | NOT NULL | Криптографический хеш пароля (алгоритм PBKDF2) |
| IsBlocked | BIT | NOT NULL, DEFAULT 0 | Флаг постоянной блокировки аккаунта администратором |
| AccessFailedCount | INT | NOT NULL, DEFAULT 0 | Счётчик неудачных попыток входа подряд (до 5) |
| LockoutEnd | DATETIME2 | NULL | Дата и время окончания временной блокировки (15 мин) |
| CreatedAt | DATETIME2 | NOT NULL | Дата и время регистрации аккаунта |

---

### 1.3. DriverLicenses - Водительские удостоверения
Данные водительских удостоверений клиентов и результаты их модерации менеджером.

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| LicenseId | INT | PK, IDENTITY, NOT NULL | Уникальный идентификатор записи ВУ |
| UserId | INT | FK (Users.UserId), NOT NULL, UNIQUE | Владелец водительского удостоверения |
| SeriesAndNumber | NVARCHAR(20) | NOT NULL | Серия и номер водительского удостоверения |
| PhotoPath | NVARCHAR(255) | NOT NULL | Относительный путь к файлу фото ВУ на сервере |
| VerificationStatus | NVARCHAR(30) | NOT NULL | Статус проверки (На проверке, Одобрено, Отклонено) |
| VerifiedByManagerId | INT | FK (Users.UserId), NULL | Идентификатор менеджера, выполнившего проверку |
| RejectionReason | NVARCHAR(255) | NULL | Причина отклонения заявки |

---

### 1.4. Cars - Автомобили
Каталог транспортных средств автопарка компании.

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| CarId | INT | PK, IDENTITY, NOT NULL | Уникальный идентификатор автомобиля |
| Brand | NVARCHAR(50) | NOT NULL | Марка автомобиля |
| Model | NVARCHAR(50) | NOT NULL | Модель автомобиля |
| LicensePlate | NVARCHAR(15) | NOT NULL, UNIQUE | Государственный регистрационный номер |
| VinCode | NVARCHAR(17) | NOT NULL, UNIQUE | Идентификационный номер транспортного средства (VIN) |
| Year | INT | NOT NULL | Год выпуска автомобиля |
| CarClass | NVARCHAR(30) | NOT NULL | Класс автомобиля (Эконом, Комфорт, Бизнес) |
| Transmission | NVARCHAR(20) | NOT NULL | Тип коробки передач (АКПП, МКПП) |
| HourlyRate | DECIMAL(10, 2) | NOT NULL, CHECK (>= 0) | Тариф аренды в рублях за час |
| Mileage | INT | NOT NULL, CHECK (>= 0) | Текущий пробег автомобиля (в км) |
| Status | NVARCHAR(30) | NOT NULL | Текущий статус (Свободен, В аренде, На техобслуживании, Списан) |
| Latitude | FLOAT | NOT NULL | Географическая широта (для отображения на карте Leaflet) |
| Longitude | FLOAT | NOT NULL | Географическая долгота (для отображения на карте Leaflet) |
| PhotoPath | NVARCHAR(255) | NOT NULL | Относительный путь к фотографии автомобиля |

---

### 1.5. Rentals - Аренды
Заказы на краткосрочную аренду автомобилей, активные поездки и история завершённых поездок.

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| RentalId | INT | PK, IDENTITY, NOT NULL | Уникальный номер аренды |
| UserId | INT | FK (Users.UserId), NOT NULL | Клиент, оформивший аренду |
| CarId | INT | FK (Cars.CarId), NOT NULL | Арендованный автомобиль |
| StartTime | DATETIME2 | NOT NULL | Дата и время начала поездки |
| EndTime | DATETIME2 | NULL | Дата и время завершения (NULL, пока аренда активна) |
| FixedHourlyRate | DECIMAL(10, 2) | NOT NULL | Тариф аренды (руб./час), зафиксированный на момент старта |
| TotalCost | DECIMAL(10, 2) | NULL | Итоговая стоимость аренды ($S = P \times t$) |
| Status | NVARCHAR(20) | NOT NULL | Статус поездки (Активна, Завершена) |

---

### 1.6. CarIncidents - Журнал обслуживания, заправок и штрафов
Учёт эксплуатационных событий и расходов по автомобилям автопарка.

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| IncidentId | INT | PK, IDENTITY, NOT NULL | Уникальный идентификатор события |
| CarId | INT | FK (Cars.CarId), NOT NULL | Автомобиль, к которому относится запись |
| CreatedByAdminId | INT | FK (Users.UserId), NOT NULL | Администратор, добавивший запись |
| EventType | NVARCHAR(30) | NOT NULL | Тип события (Штраф, Заправка, ТО) |
| Description | NVARCHAR(255) | NOT NULL | Подробное описание события или проведённых работ |
| Amount | DECIMAL(10, 2) | NULL | Сумма штрафа или затрат на топливо/ТО |
| EventDate | DATETIME2 | NOT NULL | Дата и время события |

---

### 1.7. AuditLogs - Системный журнал безопасности
Аудит критических действий администраторов по управлению правами доступа и блокировке аккаунтов.

| Поле | Тип данных | Ключ / Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| LogId | INT | PK, IDENTITY, NOT NULL | Уникальный идентификатор записи журнала |
| AdminId | INT | FK (Users.UserId), NOT NULL | Администратор, совершивший действие |
| TargetUserId | INT | FK (Users.UserId), NOT NULL | Пользователь, над аккаунтом которого выполнено действие |
| Action | NVARCHAR(255) | NOT NULL | Описание действия |
| Timestamp | DATETIME2 | NOT NULL | Дата и время выполнения действия |

---

## 2. Связи между таблицами

1. **Roles (1) → Users (М)** (Roles.RoleId → Users.RoleId) - одна роль может быть назначена множеству пользователей.
2. **Users (1) → DriverLicenses (1)** (Users.UserId → DriverLicenses.UserId) - один клиент загружает одно водительское удостоверение.
3. **Users (1) → DriverLicenses (М)** (Users.UserId → DriverLicenses.VerifiedByManagerId) - один менеджер может проверить множество заявок на ВУ.
4. **Users (1) → Rentals (М)** (Users.UserId → Rentals.UserId) - один клиент может оформить множество аренд.
5. **Cars (1) → Rentals (М)** (Cars.CarId → Rentals.CarId) - один автомобиль может сдаваться в аренду многократно.
6. **Cars (1) → CarIncidents (М)** (Cars.CarId → CarIncidents.CarId) - по одному автомобилю может фиксироваться множество событий (ТО, заправки, штрафы).
7. **Users (1) → CarIncidents (М)** (Users.UserId → CarIncidents.CreatedByAdminId) - один администратор вносит множество записей по обслуживанию автопарка.
8. **Users (1) → AuditLogs (М)** (Users.UserId → AuditLogs.AdminId и AuditLogs.TargetUserId) - фиксация действий администраторов над учётными записями пользователей.
