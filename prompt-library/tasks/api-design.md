# API Design Prompt

## Prompt Template
```
You are a senior API designer. Design a REST API for:

**Resource**: [what the API manages]
**Users**: [who calls this API]
**Operations needed**: [list CRUD + custom actions]

## Deliverables

### 1. Resource Model
TypeScript interface for the data shape, including:
- Required fields
- Optional fields  
- Field types and constraints
- Relationships to other resources

### 2. Endpoint List
| Method | Path | Description | Auth Required |
|--------|------|-------------|---------------|

### 3. Request/Response Schemas
For each endpoint:
- Request body (if applicable)
- Successful response (200/201)
- Error responses with status codes

### 4. Error Format (standardized)
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Human readable message",
    "details": [{ "field": "email", "issue": "Invalid format" }]
  }
}
```

### 5. Design Decisions
Document 2-3 key design choices made and why.

---
[API REQUIREMENTS BELOW]
```
