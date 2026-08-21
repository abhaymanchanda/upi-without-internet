# \# UPI Without Internet

# 

# A Spring Boot prototype that demonstrates how payment instructions can be transferred through an offline mesh network and settled later when a device with internet connectivity becomes available.

# 

# The project simulates the complete flow on a single machine, so no physical Bluetooth hardware is required.

# 

# \## Overview

# 

# The idea is to allow a payment instruction to move between nearby devices while the sender and intermediate devices are offline.

# 

# The application simulates:

# 

# \- Creating a payment while offline

# \- Encrypting payment information

# \- Passing encrypted packets between virtual devices

# \- Forwarding packets through a mesh network

# \- Uploading packets when a bridge device gets internet access

# \- Preventing duplicate settlement

# \- Detecting tampered or replayed packets

# \- Debiting the sender and crediting the receiver

# 

# > \*\*Note:\*\* This is a prototype/simulation and is not a real UPI implementation or a production payment system.

# 

# \## Key Features

# 

# \### Offline Mesh Simulation

# 

# The project uses virtual devices to simulate a Bluetooth-style mesh network. Payment packets can move from one device to another before eventually reaching a bridge device with internet connectivity.

# 

# \### Hybrid Encryption

# 

# Payment data is protected using:

# 

# \- RSA-OAEP for encrypting the AES key

# \- AES-256-GCM for encrypting the payment payload

# \- SHA-256 for generating a ciphertext hash

# 

# Intermediate devices only carry encrypted data and cannot read the payment details.

# 

# \### Idempotent Settlement

# 

# The same payment may reach the backend through multiple bridge devices.

# 

# To prevent multiple settlements, the backend generates a SHA-256 hash of the ciphertext and uses an atomic `putIfAbsent` operation to identify duplicate packets.

# 

# Only the first valid delivery is processed.

# 

# \### Replay Protection

# 

# Each payment contains:

# 

# \- A timestamp

# \- A unique nonce

# 

# The backend checks the timestamp before settlement and rejects packets that are outside the allowed time window.

# 

# \### Transaction Settlement

# 

# Once a packet passes validation:

# 

# 1\. The encrypted payload is decrypted.

# 2\. The payment timestamp is checked.

# 3\. The sender account is debited.

# 4\. The receiver account is credited.

# 5\. A transaction is recorded in the ledger.

# 

# The settlement operation is performed inside a database transaction.

# 

# \## Tech Stack

# 

# \- \*\*Java 17\*\*

# \- \*\*Spring Boot\*\*

# \- \*\*Spring Data JPA\*\*

# \- \*\*H2 Database\*\*

# \- \*\*Maven\*\*

# \- \*\*HTML / CSS / JavaScript\*\*

# \- \*\*RSA-OAEP\*\*

# \- \*\*AES-256-GCM\*\*

# \- \*\*JUnit\*\*

# 

# \## Architecture

# 

# ```text

# Offline Sender

# &#x20;    |

# &#x20;    | Encrypted Payment Packet

# &#x20;    v

# Virtual Device

# &#x20;    |

# &#x20;    | Mesh / Gossip

# &#x20;    v

# Virtual Device

# &#x20;    |

# &#x20;    | Mesh / Gossip

# &#x20;    v

# Bridge Device

# &#x20;    |

# &#x20;    | Internet Available

# &#x20;    v

# Spring Boot Backend

# &#x20;    |

# &#x20;    +--> Validate Packet

# &#x20;    |

# &#x20;    +--> Check Idempotency

# &#x20;    |

# &#x20;    +--> Decrypt Payload

# &#x20;    |

# &#x20;    +--> Check Freshness

# &#x20;    |

# &#x20;    +--> Settle Transaction

# &#x20;    |

# &#x20;    +--> Record Transaction

# ```

# 

# \## Payment Flow

# 

# \### 1. Create Payment

# 

# A payment is created with details such as:

# 

# \- Sender

# \- Receiver

# \- Amount

# \- Nonce

# \- Timestamp

# 

# The payment instruction is encrypted before being added to the mesh.

# 

# \### 2. Add Packet to Mesh

# 

# The encrypted payment is wrapped inside a `MeshPacket` containing metadata such as the packet ID, creation time and TTL.

# 

# \### 3. Gossip Between Devices

# 

# Virtual devices exchange packets with other devices in the simulated mesh.

# 

# The TTL is reduced as the packet moves through the network.

# 

# \### 4. Bridge Upload

# 

# A bridge device represents a phone that has regained internet connectivity.

# 

# It uploads the packets it has received to:

# 

# ```text

# POST /api/bridge/ingest

# ```

# 

# \### 5. Backend Processing

# 

# The backend processes the packet using the following flow:

# 

# ```text

# Receive Packet

# &#x20;     ↓

# Generate Ciphertext Hash

# &#x20;     ↓

# Check Duplicate

# &#x20;     ↓

# Decrypt Payload

# &#x20;     ↓

# Validate Timestamp

# &#x20;     ↓

# Settle Payment

# &#x20;     ↓

# Record Transaction

# ```

# 

# \## API Endpoints

# 

# | Method | Endpoint | Description |

# |--------|----------|-------------|

# | GET | `/` | Opens the dashboard |

# | GET | `/api/server-key` | Returns the server public key |

# | GET | `/api/accounts` | Returns account balances |

# | GET | `/api/transactions` | Returns recent transactions |

# | GET | `/api/mesh/state` | Returns current mesh state |

# | POST | `/api/demo/send` | Creates and injects a demo payment |

# | POST | `/api/mesh/gossip` | Runs a mesh gossip round |

# | POST | `/api/mesh/flush` | Uploads packets from bridge devices |

# | POST | `/api/mesh/reset` | Resets the mesh and idempotency state |

# | POST | `/api/bridge/ingest` | Processes an uploaded payment packet |

# | GET | `/h2-console` | Opens the H2 database console |

# 

# \## Project Structure

# 

# ```text

# upi-without-internet/

# │

# ├── pom.xml

# ├── mvnw

# ├── mvnw.cmd

# ├── README.md

# │

# └── src/

# &#x20;   ├── main/

# &#x20;   │   ├── java/com/demo/upimesh/

# &#x20;   │   │

# &#x20;   │   ├── config/

# &#x20;   │   │   └── AppConfig.java

# &#x20;   │   │

# &#x20;   │   ├── controller/

# &#x20;   │   │   ├── ApiController.java

# &#x20;   │   │   └── DashboardController.java

# &#x20;   │   │

# &#x20;   │   ├── crypto/

# &#x20;   │   │   ├── HybridCryptoService.java

# &#x20;   │   │   └── ServerKeyHolder.java

# &#x20;   │   │

# &#x20;   │   ├── model/

# &#x20;   │   │   ├── Account.java

# &#x20;   │   │   ├── AccountRepository.java

# &#x20;   │   │   ├── MeshPacket.java

# &#x20;   │   │   ├── PaymentInstruction.java

# &#x20;   │   │   ├── Transaction.java

# &#x20;   │   │   └── TransactionRepository.java

# &#x20;   │   │

# &#x20;   │   └── service/

# &#x20;   │       ├── BridgeIngestionService.java

# &#x20;   │       ├── DemoService.java

# &#x20;   │       ├── IdempotencyService.java

# &#x20;   │       ├── MeshSimulatorService.java

# &#x20;   │       ├── SettlementService.java

# &#x20;   │       └── VirtualDevice.java

# &#x20;   │

# &#x20;   ├── main/resources/

# &#x20;   │   ├── application.properties

# &#x20;   │   └── templates/

# &#x20;   │       └── dashboard.html

# &#x20;   │

# &#x20;   └── test/

# &#x20;       └── java/com/demo/upimesh/

# &#x20;           └── IdempotencyConcurrencyTest.java

# ```

# 

# \## Getting Started

# 

# \### Requirements

# 

# \- JDK 17 or later

# \- Git

# \- Windows, macOS or Linux

# 

# The project includes the Maven Wrapper, so Maven does not need to be installed separately.

# 

# \### Run on Windows

# 

# Open a terminal in the project directory and run:

# 

# ```cmd

# mvnw.cmd spring-boot:run

# ```

# 

# \### Run on macOS / Linux

# 

# ```bash

# ./mvnw spring-boot:run

# ```

# 

# Once the application starts, open:

# 

# ```text

# http://localhost:8080

# ```

# 

# The application provides a dashboard for creating payments, running mesh rounds and uploading packets from bridge devices.

# 

# \## Running Tests

# 

# To run the complete test suite:

# 

# ```cmd

# mvnw.cmd test

# ```

# 

# The tests include scenarios for:

# 

# \- Encryption and decryption

# \- Tampered ciphertext

# \- Concurrent duplicate payment delivery

# 

# A key concurrency test verifies that when the same packet is delivered simultaneously by multiple bridge threads, the payment is settled only once.

# 

# \## Database

# 

# The prototype uses an in-memory H2 database.

# 

# H2 Console:

# 

# ```text

# http://localhost:8080/h2-console

# ```

# 

# Default JDBC URL:

# 

# ```text

# jdbc:h2:mem:upimesh

# ```

# 

# Username:

# 

# ```text

# sa

# ```

# 

# Password:

# 

# ```text

# ```

# 

# \## Security Considerations

# 

# The prototype demonstrates several security concepts:

# 

# \- End-to-end encrypted payment payloads

# \- Authenticated encryption using AES-GCM

# \- RSA-based key encryption

# \- Ciphertext hashing

# \- Idempotent transaction processing

# \- Timestamp-based freshness validation

# \- Database-level uniqueness for transaction protection

# \- Optimistic locking for account updates

# 

# These mechanisms demonstrate the core engineering concepts, but they are not sufficient for a real financial payment system.

# 

# \## Current Limitations

# 

# This project is intentionally a prototype.

# 

# \### Simulated Mesh

# 

# The mesh network is implemented using virtual devices rather than actual Bluetooth or Wi-Fi communication.

# 

# \### In-Memory Database

# 

# H2 is used for demonstration purposes. A production system would require a persistent and highly available database.

# 

# \### Local Idempotency Store

# 

# The current implementation uses an in-memory concurrent map for idempotency. A distributed deployment would require a shared store such as Redis.

# 

# \### Key Management

# 

# The cryptographic keys are generated by the application. A production system would require secure key storage and rotation.

# 

# \### Payment Infrastructure

# 

# This project does not connect to real UPI, banks, NPCI infrastructure or real user accounts.

# 

# \## Future Improvements

# 

# Possible improvements include:

# 

# \- Real Bluetooth Low Energy communication

# \- Android client implementation

# \- Persistent database

# \- Distributed idempotency using Redis

# \- Secure key management using KMS/HSM

# \- Authentication for bridge devices

# \- Rate limiting and monitoring

# \- Production-grade transaction infrastructure

# \- Better offline balance management

# 

# \## Purpose

# 

# This project was built as a technical prototype to explore how encrypted payment instructions, mesh networking, duplicate detection and deferred settlement could work together in a low-connectivity environment.

# 

# \---

# 

# \*\*Built with Java, Spring Boot and a simulated offline mesh network.\*\*

