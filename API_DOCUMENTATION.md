# API Documentation

Complete API documentation for the Employee Management App backend integration.

## Base URL

```
https://cafm.zenapi.co.in/api
```

All API endpoints are relative to this base URL.

## Authentication

Most endpoints require authentication via Bearer token in the Authorization header:

```
Authorization: Bearer {token}
```

The token is obtained from the login endpoint and stored in SharedPreferences.

---

## Authentication APIs

### Register User

Register a new user in the system.

**Endpoint:** `POST /auth/register`

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john.doe@example.com",
  "password": "securePassword123",
  "role": "User",
  "projects": ["Project 1", "Project 2"]
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "id": "user123",
    "name": "John Doe",
    "email": "john.doe@example.com",
    "role": "User"
  }
}
```

**Error Response (400 Bad Request):**
```json
{
  "success": false,
  "message": "Email already exists"
}
```

---

### Login

Authenticate a user and receive an access token.

**Endpoint:** `POST /auth/login`

**Request Body:**
```json
{
  "email": "john.doe@example.com",
  "password": "securePassword123"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "user123",
      "name": "John Doe",
      "email": "john.doe@example.com",
      "employeeId": "EMP001",
      "role": "User",
      "employeePhoto": "https://example.com/photo.jpg"
    }
  }
}
```

**Error Response (401 Unauthorized):**
```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

---

### Request Password Reset

Request a password reset token via email.

**Endpoint:** `POST /auth/request-password-reset`

**Request Body:**
```json
{
  "email": "john.doe@example.com"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Password reset token sent to email"
}
```

---

### Reset Password

Reset password using the token received via email.

**Endpoint:** `POST /auth/auth/reset-password`

**Request Body:**
```json
{
  "token": "reset_token_here",
  "newPassword": "newSecurePassword123"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Password reset successfully"
}
```

---

## Attendance APIs

### Mark Attendance with Photo

Mark attendance with photo capture and location.

**Endpoint:** `POST /attendance/{employeeId}/mark-with-photo`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Request Body:**
```json
{
  "photo": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA...",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "attendanceType": "office",
  "timestamp": "2024-12-25T09:00:00Z",
  "purpose": "Site Visit",
  "description": "Client meeting",
  "visitPhoto": "data:image/png;base64,..."
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Attendance marked successfully",
  "data": {
    "id": "attendance123",
    "employeeId": "EMP001",
    "timestamp": "2024-12-25T09:00:00Z",
    "status": "Present"
  }
}
```

**Attendance Types:**
- `"office"` - Office-based attendance
- `"remote"` - Remote work attendance
- `"inhouse"` - In-house attendance

---

### Get Monthly Statistics

Get attendance statistics for a specific month.

**Endpoint:** `GET /attendance/{employeeId}/monthly-stats`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Query Parameters:**
- `month` (integer, optional): Month number (1-12)
- `year` (integer, optional): Year (e.g., 2024)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "totalLeaves": 5,
    "presentDays": 20,
    "absentDays": 3,
    "lateArrivals": 2,
    "workingDays": 23,
    "summary": {
      "punctualityIssues": {
        "lateArrivals": 2
      }
    }
  }
}
```

---

### Get Recent Activities

Get recent attendance activities for an employee.

**Endpoint:** `GET /attendance/{employeeId}/recent-activities`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "activities": [
      {
        "date": "2024-12-25",
        "status": "Present",
        "time": "09:00 AM",
        "isLate": false
      },
      {
        "date": "2024-12-24",
        "status": "Present",
        "time": "09:15 AM",
        "isLate": true
      }
    ]
  }
}
```

---

### Get Attendance Report

Get detailed attendance report for a date range.

**Endpoint:** `GET /attendance/{employeeId}/report`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Query Parameters:**
- `startDate` (string, required): Start date in YYYY-MM-DD format
- `endDate` (string, required): End date in YYYY-MM-DD format

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "employeeId": "EMP001",
    "startDate": "2024-12-01",
    "endDate": "2024-12-31",
    "records": [
      {
        "date": "2024-12-25",
        "status": "Present",
        "punchIn": "09:00 AM",
        "punchOut": "06:00 PM",
        "location": {
          "latitude": 12.9716,
          "longitude": 77.5946
        }
      }
    ],
    "summary": {
      "totalDays": 31,
      "presentDays": 20,
      "absentDays": 3,
      "leaveDays": 5
    }
  }
}
```

---

### Get Performance Overview

Get performance overview for an employee.

**Endpoint:** `GET /attendance/{employeeId}/performance`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Query Parameters:**
- `startDate` (string, optional): Start date in YYYY-MM-DD format
- `endDate` (string, optional): End date in YYYY-MM-DD format

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "attendanceRate": 95.5,
    "punctualityRate": 90.0,
    "totalHours": 160,
    "averageHoursPerDay": 8.0
  }
}
```

---

## Leave Management APIs

### Request Leave

Submit a leave request.

**Endpoint:** `POST /leave/request`

**Request Body:**
```json
{
  "employeeId": "EMP001",
  "startDate": "2024-12-25",
  "endDate": "2024-12-27",
  "leaveType": "Sick Leave",
  "reason": "Medical appointment"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Leave request submitted successfully",
  "data": {
    "id": "leave123",
    "status": "PENDING",
    "startDate": "2024-12-25",
    "endDate": "2024-12-27"
  }
}
```

**Leave Types:**
- Sick Leave
- Casual Leave
- Annual Leave
- Emergency Leave

---

### Get Leave Balance

Get current leave balance for an employee.

**Endpoint:** `GET /leave/balance/{employeeId}`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Headers:**
- `Authorization: Bearer {token}` (required)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "sickLeave": 5,
    "casualLeave": 10,
    "annualLeave": 15,
    "emergencyLeave": 3,
    "totalAvailable": 33,
    "totalUsed": 7,
    "totalRemaining": 26
  }
}
```

---

### Get Leave History

Get leave request history for an employee.

**Endpoint:** `GET /leave/history/{employeeId}`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Response (200 OK):**
```json
{
  "success": true,
  "leaveHistory": [
    {
      "id": "leave123",
      "startDate": "2024-12-25",
      "endDate": "2024-12-27",
      "leaveType": "Sick Leave",
      "reason": "Medical appointment",
      "status": "APPROVED",
      "appliedDate": "2024-12-20"
    }
  ]
}
```

**Status Values:**
- `PENDING` - Awaiting approval
- `APPROVED` - Leave approved
- `REJECTED` - Leave rejected

---

## Salary APIs

### Get Monthly Salary

Get salary details for a specific month.

**Endpoint:** `POST /salary/monthly/{employeeId}/{month}`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier
- `month` (string): Month in format "MM" or "YYYY-MM"

**Request Body:**
```json
{
  "password": "userPassword"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "employeeId": "EMP001",
    "month": "12",
    "year": "2024",
    "basicSalary": 50000,
    "allowances": 10000,
    "deductions": 5000,
    "netSalary": 55000,
    "payDate": "2024-12-31"
  }
}
```

---

### Get Salary History

Get salary history for a date range.

**Endpoint:** `POST /salary/history/{employeeId}`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Request Body:**
```json
{
  "password": "userPassword",
  "startDate": "2024-01-01",
  "endDate": "2024-12-31"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "employeeId": "EMP001",
    "records": [
      {
        "month": "12",
        "year": "2024",
        "netSalary": 55000,
        "payDate": "2024-12-31"
      }
    ]
  }
}
```

---

## Employee APIs

### Get Employee QR Code Data

Get employee data for QR code scanning.

**Endpoint:** `GET /qr-code/{employeeId}`

**Path Parameters:**
- `employeeId` (string): Employee's unique identifier

**Response (200 OK):**
```json
{
  "employeeId": "EMP001",
  "fullName": "John Doe",
  "employeeImage": "https://example.com/photo.jpg",
  "projectName": "Project Alpha",
  "workType": "office"
}
```

**Work Types:**
- `"office"` - Office-based work
- `"remote"` - Remote work

---

## Project APIs

### Get All Projects

Get list of all available projects.

**Endpoint:** `GET /projects`

**Headers:**
- `Authorization: Bearer {token}` (required)

**Response (200 OK):**
```json
{
  "projects": [
    {
      "id": "proj1",
      "projectName": "Project Alpha",
      "description": "Project description"
    }
  ]
}
```

---

## Location APIs

### Update Location

Update employee's current location.

**Endpoint:** `POST /location/update`

**Request Body:**
```json
{
  "employeeId": "EMP001",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "timestamp": "2024-12-25T09:00:00Z"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Location updated successfully"
}
```

---

## Error Responses

All endpoints may return the following error responses:

### 400 Bad Request
```json
{
  "success": false,
  "message": "Invalid request parameters"
}
```

### 401 Unauthorized
```json
{
  "success": false,
  "message": "Authentication required"
}
```

### 403 Forbidden
```json
{
  "success": false,
  "message": "Access denied"
}
```

### 404 Not Found
```json
{
  "success": false,
  "message": "Resource not found"
}
```

### 500 Internal Server Error
```json
{
  "success": false,
  "message": "Internal server error"
}
```

---

## Rate Limiting

API requests are rate-limited to prevent abuse:
- **Authentication endpoints**: 5 requests per minute
- **Other endpoints**: 60 requests per minute

Rate limit headers are included in responses:
```
X-RateLimit-Limit: 60
X-RateLimit-Remaining: 59
X-RateLimit-Reset: 1609459200
```

---

## Best Practices

1. **Always include Authorization header** for protected endpoints
2. **Handle errors gracefully** - Check `success` field in responses
3. **Validate input** before sending requests
4. **Use appropriate HTTP methods** (GET for retrieval, POST for creation)
5. **Implement retry logic** for network failures
6. **Cache responses** where appropriate to reduce API calls
7. **Handle rate limiting** by implementing exponential backoff

---

## Support

For API issues or questions:
- Check error messages in responses
- Verify authentication token is valid
- Ensure request format matches documentation
- Contact backend team for assistance

