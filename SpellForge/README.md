# SpellForge - Magical Artifact Crafting System

A mystical smart contract for managing magical forges, crafting enchantments, and training apprentices in the arcane arts on the Stacks blockchain.

## 🔮 Overview

SpellForge empowers enchanters to ignite magical forges, craft powerful enchantments across five elemental disciplines, and distribute magical knowledge to worthy apprentices. Perfect for magical NFT systems, fantasy RPG economies, and enchantment-based gaming mechanics.

## 📋 Table of Contents

- [Features](#features)
- [Magical Lore](#magical-lore)
- [Installation](#installation)
- [Usage Guide](#usage-guide)
- [Function Reference](#function-reference)
- [Data Structures](#data-structures)
- [Magic Elements](#magic-elements)
- [Error Codes](#error-codes)
- [Security](#security)
- [Examples](#examples)
- [Game Integration](#game-integration)

## ✨ Features

### Core Magical Abilities
- **Forge Ignition** - Channel primal energies to create magical workshops
- **Enchantment Crafting** - Imbue items with power (1-100 levels) across elements
- **Apprentice Training** - Share magical knowledge with students
- **Ritual Performance** - Maintain forge energy through ceremonies
- **Forge Extinguishment** - Seal completed magical works
- **Spell Notes** - Attach mystical documentation to enchantments

### Arcane Security
- ✅ Guardian oversight (dual-authority protection)
- ✅ Self-enchantment prevention
- ✅ Power level validation (1-100)
- ✅ Elemental affinity verification
- ✅ Sealed forge protection
- ✅ Total power overflow prevention

## 📖 Magical Lore

### The SpellForge Chronicles

In ages past, the first archmages discovered that magic could be woven into physical forms through specialized forges. These aren't ordinary smithies—they are convergence points where the veil between worlds grows thin, allowing enchanters to shape reality itself.

Each forge requires a guardian: a powerful mage who serves as the final seal and protector. When an enchanter completes their work, only the guardian can extinguish the forge, permanently binding all enchantments into the fabric of reality.

### The Five Elements

Magic flows through five primal channels:

**ARCANE** 🌟 - Pure magical essence, unbound by physical laws  
*"The foundation of all magic"*

**FLAME** 🔥 - Destructive fire, purifying heat  
*"Burn away the old, forge the new"*

**FROST** ❄️ - Binding ice, preserving cold  
*"Freeze time itself"*

**NATURE** 🌿 - Life force, growth energy  
*"The eternal cycle"*

**VOID** 🌑 - Entropy, consuming darkness  
*"Where all returns"*

## 📦 Installation

### Prerequisites

```bash
# Install Clarinet
brew install clarinet

# Verify
clarinet --version
```

### Quick Setup

```bash
# Create project
clarinet new spellforge
cd spellforge

# Add contract
cp spellforge.clar contracts/

# Verify
clarinet check

# Deploy to testnet
clarinet deploy --testnet
```

## 📖 Usage Guide

### Step 1: Ignite Your Forge

Every enchanter begins by igniting a forge with guardian protection.

```clarity
;; Ignite forge with trusted guardian
(contract-call? .spellforge ignite-forge 'SP2GUARDIAN_ADDRESS)
```

**Why a Guardian?**
- Provides mystical oversight
- Prevents unilateral forge sealing
- Protects against dark magic
- Can extinguish forge when work is complete

**Requirements:**
- Guardian must be different from enchanter
- One forge per enchanter
- Returns: `(ok true)` on success

### Step 2: Craft Enchantments

Channel your power to create magical artifacts for apprentices.

```clarity
;; Craft ARCANE enchantment at 75 power
(contract-call? .spellforge craft-enchantment
    'SP2APPRENTICE_ADDRESS
    u75
    "ARCANE"
    (some u"Woven from starlight, this enchantment grants wisdom beyond mortal ken"))
```

**Parameters Deep Dive:**
- `apprentice` - Recipient of the enchantment
- `power` - Magical intensity (1-100)
  - 1-25: Novice enchantments
  - 26-50: Adept workings
  - 51-75: Master craftsmanship
  - 76-100: Legendary artifacts
- `element` - Magical affinity
- `notes` - Spell documentation (optional, max 256 chars)

**Power Distribution Example:**
```clarity
;; You have 100 total power to distribute

;; Apprentice 1: Strong FLAME enchantment
(contract-call? .spellforge craft-enchantment
    'SP2APP1 u60 "FLAME" (some u"Phoenix fire"))

;; Apprentice 2: Moderate FROST enchantment  
(contract-call? .spellforge craft-enchantment
    'SP2APP2 u40 "FROST" (some u"Winter's embrace"))

;; Total: 60 + 40 = 100 (maximum reached)
```

### Step 3: Perform Rituals

Maintain forge energy through magical ceremonies.

```clarity
;; Perform ritual with custom duration (90 days)
(contract-call? .spellforge perform-ritual (some u7776000))

;; Or use default ritual period
(contract-call? .spellforge perform-ritual none)
```

**Ritual Purposes:**
- Maintain forge stability
- Track enchanter activity
- Prevent magical decay
- Establish mystical rhythm

### Step 4: Extinguish the Forge

When all enchantments are complete, the guardian seals the forge.

```clarity
;; Guardian performs extinguishment ceremony
(contract-call? .spellforge extinguish-forge 'SP2ENCHANTER_ADDRESS)
```

**Effects:**
- Forge permanently sealed
- No new enchantments possible
- All magic crystallized
- Immutable record created

## 📚 Function Reference

### Public Functions

#### `ignite-forge`
```clarity
(define-public (ignite-forge (guardian principal)) ...)
```

**Purpose:** Create a new magical forge  
**Caller:** Enchanter  
**Gas Cost:** ~5,000 µSTX

**Success:**
```clarity
(ok true)
```

**Errors:**
- `ERR-INVALID-GUARDIAN (u405)` - Guardian cannot be enchanter
- `ERR-FORGE-EXISTS (u401)` - Enchanter already has active forge

**Example:**
```clarity
(contract-call? .spellforge ignite-forge 'SP2TRUSTED_MAGE)
```

---

#### `craft-enchantment`
```clarity
(define-public (craft-enchantment 
    (apprentice principal) 
    (power uint) 
    (element (string-ascii 6)) 
    (notes (optional (string-utf8 256)))) ...)
```

**Purpose:** Create magical enchantment for apprentice  
**Caller:** Enchanter with active forge  
**Gas Cost:** ~8,000 µSTX

**Validation Rules:**
1. Apprentice ≠ Enchanter
2. Power: 1-100
3. Element must be valid (ARCANE, FLAME, FROST, NATURE, VOID)
4. Total power across all apprentices ≤ 100
5. Forge must not be sealed

**Auto-Update:**
If apprentice already has enchantment, it's replaced and totals are adjusted.

**Errors:**
- `ERR-FORGE-NOT-FOUND (u402)`
- `ERR-INVALID-APPRENTICE (u403)`
- `ERR-FORGE-SEALED (u404)`
- `ERR-INVALID-ELEMENT (u406)`
- `ERR-INVALID-POWER (u407)`

---

#### `perform-ritual`
```clarity
(define-public (perform-ritual (duration (optional uint))) ...)
```

**Purpose:** Record magical ceremony  
**Caller:** Any enchanter  
**Gas Cost:** ~4,000 µSTX

**Parameters:**
- `duration` - Ritual period in blocks (optional)
- Default: 2,592,000 blocks (~30 days)

**Returns:** `(ok true)`

---

#### `extinguish-forge`
```clarity
(define-public (extinguish-forge (enchanter principal)) ...)
```

**Purpose:** Permanently seal forge  
**Caller:** Guardian (must match forge guardian)  
**Gas Cost:** ~6,000 µSTX

**Requirements:**
- Only designated guardian can call
- Forge must exist and not be sealed
- Irreversible operation

**Errors:**
- `ERR-NOT-ENCHANTER (u400)`
- `ERR-FORGE-NOT-FOUND (u402)`
- `ERR-FORGE-SEALED (u404)`

---
