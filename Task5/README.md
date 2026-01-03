# Проектирование GraphQL API

## Описание проблемы
- Потребители данных сервиса client-info могут требовать абсолютно разные данные
- Общий аттрибутивный состав карточки клиента достигает 500 штук. 
- Разработано много отдельных ресурсов, с помощью которых можно запрашивать отдельные объекты данных клиента: контакты, документы, родственники и так далее.
- Такая реализация кратно увеличивает нагрузку и RPS сервиса client-info (в рамках одного сценария могут потребоваться сразу несколько объектов данных)
- Предоставить один ресурс для получения данных невозможно из-за большого объема данных

Рекомендовано перевести REST API сервиса client-info на GraphQL

## Текущий состав данных
Ключевые ресурсы:
- ```Client``` (клиент) - основная сущность
- ```Document``` (документы) - связаны с клиентом
- ```Relative``` (родственники) - связаны с клиентом

Операции:
- ```GET /clients/{id}``` - получение информации о клиенте
- ```GET /clients/{id}/documents``` - получение документов клиента
- ```GET /clients/{id}/relatives``` - получение родственников клиента

Потенциальные операции:
- Обновление, создание клиента
- Добавление документа
- Добавление родственника, обновление данных родственника

## GraphQL Схема
```
# Типы данных
type Client {
  id: ID!
  name: String!
  age: Int!
  documents: [Document!]  # связь с документами
  relatives: [Relative!]  # связь с родственниками
}

type Document {
  id: ID!
  type: String!
  number: String!
  issueDate: String!
  expiryDate: String
  client: Client!  # (обратная связь может понадобиться для получения документов с информацией об основном клиенте)
}

type Relative {
  id: ID!
  relationType: String!
  name: String!
  age: Int!
  client: Client!  # (обратная связь может понадобиться для получения родственников с информацией об основном клиенте)
}

# Запросы (Queries)
type Query {
  # Получить клиента по ID с возможностью выбрать нужные поля
  client(id: ID!): Client
  
  # Получить документ по ID
  document(id: ID!): Document
  
  # Получить родственника по ID
  relative(id: ID!): Relative
  
  # Дополнительные запросы для гибкости
  clients(ids: [ID!]): [Client!]
}

# Мутации (Mutations) - если потребуется в будущем
type Mutation {
  createClient(input: ClientInput!): Client!
  updateClient(id: ID!, input: ClientInput!): Client!
  createDocument(clientId: ID!, input: DocumentInput!): Document!
  createRelative(clientId: ID!, input: RelativeInput!): Relative!
  updateRelative(clientId: ID!, input: RelativeInput!): Relative!
}

# Input типы для мутаций
input ClientInput {
  name: String!
  age: Int!
}

input DocumentInput {
  type: String!
  number: String!
  issueDate: String!
  expiryDate: String
}

input RelativeInput {
  relationType: String!
  name: String!
  age: Int!
}
```

## Примеры запросов
1. Получить базовую информацию о клиенте (эквивалент REST GET /clients/{id}):

```
query {
  client(id: "123") {
    id
    name
    age
  }
}
```
2. Получить клиента с документами (заменяет 2 REST запроса):

```
query {
  client(id: "123") {
    id
    name
    documents {
      id
      type
      number
      issueDate
    }
  }
}
```
3. Получить клиента с родственниками (заменяет 2 REST запроса):

```
query {
  client(id: "123") {
    id
    name
    relatives {
      relationType
      name
      age
    }
  }
}
```

4. Получить полную информацию за один запрос (заменяет 3 REST запроса):

```
query {
  client(id: "123") {
    id
    name
    age
    documents {
      type
      number
      issueDate
    }
    relatives {
      relationType
      name
    }
  }
}
```
5. Получить документы с информацией о владельце:

```
query {
  document(id: "doc-123") {
    type
    number
    client {
      name
      age
    }
  }
}
```

