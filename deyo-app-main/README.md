# Deyo App Backend

A Node.js/Express backend API for the Deyo App - a game application with user authentication, game level management, and player progress tracking.

## Features

- User authentication and authorization
- Game level management
- Letter and sound management
- Player progress tracking
- File upload handling
- Email notifications
- Firebase integration
- Google Cloud Storage integration

## Tech Stack

- **Runtime:** Node.js
- **Framework:** Express.js
- **Database:** MongoDB (Mongoose)
- **Authentication:** JWT, Passport.js
- **Cloud Services:** Firebase, Google Cloud Storage
- **Documentation:** Swagger/OpenAPI

## Quick Start

### Prerequisites

- Node.js (v14 or higher)
- MongoDB
- Firebase project setup
- Google Cloud Storage setup

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   npm install
   ```

3. Set up environment variables:
   - Create `.env.development` for development
   - Create `.env.production` for production
   - Configure database, Firebase, and other service credentials

4. Start the development server:
   ```bash
   npm run dev
   ```

5. Start the production server:
   ```bash
   npm start
   ```

## API Documentation

The API documentation is available via Swagger UI when the server is running:
- Local: `http://localhost:8000/api-docs`
- Production: `https://app.koreankey.com/api-docs`

## Environment Configuration

The application supports different environments:
- Development: `.env.development`
- Production: `.env.production`

## Docker Support

The project includes Docker configuration:
```bash
docker-compose up
```

## Project Structure

```
├── config/          # Configuration files
├── controllers/     # Route controllers
├── middlewares/     # Express middlewares
├── models/          # Database models
├── routes/          # API routes
├── utils/           # Utility functions
├── views/           # Email templates
├── uploads/         # File uploads
└── doc/             # API documentation
```

## License

ISC
