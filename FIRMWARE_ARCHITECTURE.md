# Firmware Architecture — ModularSplitKeyboard v0.1

## Overview

Unified nRF52840 firmware running on all modules (left half, right half, tenkey). Each module adapts its behavior based on detected role and connectivity state.

**Principles:**
- Single codebase, compile-time role selection
- Event-driven architecture (matrix scans, wireless events, USB events)
- Efficient state machine for mode transitions
- Low latency sync between modules (<5ms)

---

## 1. Module Roles & Detection

### Role Detection Flow

On boot:
1. **Check USB connection** → If plugged in, go to USB_MASTER
2. **Check Hall sensor** → If docked, wait for pairing signal
3. **Scan for wireless** → If peer detected, become SLAVE
4. **Fall back** → Become STANDALONE

### Role Definitions

| Role | Module | Primary Connection | Matrix | Description |
|------|--------|-------------------|--------|-------------|
| **USB_MASTER** | Left/Right/Tenkey | USB-C to PC | Scans locally | Wired mode — broadcasts matrix over USB, BLE, ESB |
| **BLE_MASTER** | Left/Right/Tenkey | BLE to PC | Scans locally | Wireless master — handles BLE link, syncs ESB slaves |
| **ESB_SLAVE** | Right or Tenkey | ESB from left | Disabled | Sends matrix to left via 2.4GHz, listens for config |
| **STANDALONE** | Any module | None | Scans locally | Standalone mode — local RGB/encoder only, no output |
| **DOCKED** | Right (when left present) | Charging via daisy-chain | Disabled | Powered mode — charges internal battery, waits for PC connection |

### State Machine

```
┌─────────────┐
│    BOOT     │
└──────┬──────┘
       │
       ├─→ USB plugged? ──→ USB_MASTER (scan matrix, output USB)
       │
       ├─→ Hall sensor active? ──→ DOCKED (await connection)
       │
       ├─→ ESB peer found? ──→ ESB_SLAVE (listen for matrix)
       │
       └─→ Timeout ──→ STANDALONE (local only)
```

---

## 2. Hardware Abstraction Layer (HAL)

### Core Modules

**`hal/board.h`** — Pinout & MCU config
```c
#define MCU_nRF52840
#define LFCLK_SOURCE    NRF_LFCLK_XTAL  // 32.768 kHz

// GPIO Definitions
#define PIN_MATRIX_ROW_0      2
#define PIN_MATRIX_COL_0      26
#define PIN_RGB_DATA          29
#define PIN_ENCODER_A         3
#define PIN_ENCODER_B         4
#define PIN_ENCODER_SW        5
#define PIN_HALL_SENSOR       8
#define PIN_USB_DN            19
#define PIN_USB_DP            20
#define PIN_BATT_ADC          28
#define PIN_OLED_SDA          14
#define PIN_OLED_SCL          15

// Module Config (compile-time)
#if defined(MODULE_LEFT)
#define NUM_ROWS    6
#define NUM_COLS    11
#define HAS_ENCODER 0
#define HAS_OLED    0
#elif defined(MODULE_RIGHT)
#define NUM_ROWS    6
#define NUM_COLS    11
#define HAS_ENCODER 0
#define HAS_OLED    0
#elif defined(MODULE_TENKEY)
#define NUM_ROWS    5
#define NUM_COLS    4
#define HAS_ENCODER 1
#define HAS_OLED    1
#endif
```

**`hal/matrix.h`** — Key matrix scanning
```c
void matrix_init(void);
void matrix_scan(void);
uint8_t matrix_get_row(uint8_t row);  // Returns column bitmap
bool matrix_has_changed(void);
void matrix_reset_change_flag(void);
```

**`hal/rgb.h`** — Per-key + underglow control
```c
typedef struct {
    uint8_t r, g, b;
} color_t;

void rgb_init(void);
void rgb_set_key(uint8_t row, uint8_t col, color_t color);
void rgb_set_underglow(color_t color);
void rgb_update(void);  // Push to SK6812 chain
void rgb_enable(bool enable);
```

**`hal/battery.h`** — Power monitoring
```c
uint8_t battery_get_percent(void);  // 0–100
bool battery_is_charging(void);
void battery_init(void);
uint16_t battery_read_mv(void);
```

**`hal/hall.h`** — Dock detection
```c
bool hall_is_docked(void);
void hall_init(void);
```

**`hal/wireless.h`** — BLE + ESB
```c
// BLE
void ble_init(void);
void ble_send_report(uint8_t report_id, const uint8_t *data, uint8_t len);
bool ble_is_connected(void);

// ESB (2.4GHz)
void esb_init(void);
void esb_send_payload(const uint8_t *data, uint8_t len);
bool esb_is_connected(void);
```

**`hal/oled.h`** — 0.91" I2C display (tenkey only)
```c
void oled_init(void);
void oled_clear(void);
void oled_write_text(uint8_t x, uint8_t y, const char *text);
void oled_update(void);
```

**`hal/usb.h`** — USB HID
```c
void usb_init(void);
void usb_send_report(uint8_t report_id, const uint8_t *data, uint8_t len);
bool usb_is_connected(void);
```

---

## 3. Core State Machine

**`core/state.h`**

```c
typedef enum {
    STATE_BOOT,
    STATE_USB_MASTER,
    STATE_BLE_MASTER,
    STATE_ESB_SLAVE,
    STATE_STANDALONE,
    STATE_DOCKED,
    STATE_ERROR
} fw_state_t;

typedef struct {
    fw_state_t current;
    fw_state_t previous;
    uint32_t state_ticks;
} fw_state_machine_t;

fw_state_t fw_state_get(void);
void fw_state_set(fw_state_t new_state);
void fw_state_update(void);
```

**`core/state.c`** — State transition logic

```c
static fw_state_t role_detect(void) {
    // 1. Check USB
    if (usb_is_connected()) {
        return STATE_USB_MASTER;
    }
    
    // 2. Check Hall (docked)
    if (hall_is_docked()) {
        return STATE_DOCKED;
    }
    
    // 3. Check ESB peer (right/tenkey only)
    if (esb_init() && esb_is_connected()) {
        return STATE_ESB_SLAVE;
    }
    
    // 4. Try BLE
    if (ble_init()) {
        return STATE_BLE_MASTER;
    }
    
    // 5. Fallback
    return STATE_STANDALONE;
}

void fw_state_update(void) {
    fw_state_t next_state = state;
    
    switch (state) {
        case STATE_BOOT:
            next_state = role_detect();
            break;
            
        case STATE_USB_MASTER:
            if (!usb_is_connected()) {
                next_state = role_detect();
            }
            break;
            
        case STATE_BLE_MASTER:
            if (usb_is_connected()) {
                next_state = STATE_USB_MASTER;
            } else if (!ble_is_connected() && timeout_expired()) {
                next_state = STATE_STANDALONE;
            }
            break;
            
        case STATE_ESB_SLAVE:
            if (usb_is_connected()) {
                next_state = STATE_USB_MASTER;
            } else if (!esb_is_connected()) {
                next_state = STATE_STANDALONE;
            }
            break;
            
        case STATE_STANDALONE:
            if (usb_is_connected()) {
                next_state = STATE_USB_MASTER;
            } else if (esb_is_connected()) {
                next_state = STATE_ESB_SLAVE;
            }
            break;
            
        case STATE_DOCKED:
            if (!hall_is_docked()) {
                next_state = role_detect();
            }
            break;
    }
    
    if (next_state != state) {
        fw_state_set(next_state);
    }
}
```

---

## 4. Event Loop

**`core/scheduler.h`**

```c
typedef void (*event_handler_t)(void);

typedef struct {
    uint32_t interval_ms;
    uint32_t last_run_ms;
    event_handler_t handler;
    bool enabled;
} scheduled_task_t;

void scheduler_init(void);
void scheduler_register(scheduled_task_t *task);
void scheduler_update(void);  // Call from main loop
```

**Main loop** (`main.c`)

```c
int main(void) {
    // Initialize hardware
    board_init();
    matrix_init();
    rgb_init();
    battery_init();
    hall_init();
    wireless_init();
    
    // Register scheduled tasks
    scheduled_task_t tasks[] = {
        { 1,    0, matrix_scan,         true },    // 1ms
        { 5,    0, rgb_update,          true },    // 5ms
        { 10,   0, state_update,        true },    // 10ms
        { 100,  0, battery_monitor,     true },    // 100ms
        { 1000, 0, display_update,      true },    // 1s
    };
    
    for (int i = 0; i < ARRAY_LEN(tasks); i++) {
        scheduler_register(&tasks[i]);
    }
    
    while (1) {
        scheduler_update();
        // Sleep in low-power mode if possible
    }
}
```

---

## 5. Matrix & Key Report

**`core/matrix.c`** — Debounced key scanning

```c
#define DEBOUNCE_MS 5

typedef struct {
    uint8_t row;
    uint8_t col;
    uint8_t debounce_count;
    bool pressed;
} key_state_t;

static key_state_t matrix[NUM_ROWS][NUM_COLS];
static bool dirty = false;

void matrix_scan(void) {
    for (uint8_t r = 0; r < NUM_ROWS; r++) {
        for (uint8_t c = 0; c < NUM_COLS; c++) {
            bool is_pressed = (matrix_get_row(r) >> c) & 1;
            
            if (is_pressed != matrix[r][c].pressed) {
                matrix[r][c].debounce_count++;
                if (matrix[r][c].debounce_count > DEBOUNCE_MS) {
                    matrix[r][c].pressed = is_pressed;
                    dirty = true;
                }
            } else {
                matrix[r][c].debounce_count = 0;
            }
        }
    }
}
```

**`core/report.h`** — HID key reports

```c
#define REPORT_ID_KEYBOARD  1
#define REPORT_ID_SYSTEM    2
#define REPORT_ID_CONSUMER  3

typedef struct {
    uint8_t report_id;
    uint8_t modifier;
    uint8_t reserved;
    uint8_t keycode[6];
} keyboard_report_t;

void report_send(const keyboard_report_t *report);
```

---

## 6. Wireless Synchronization

### BLE (PC Connection)

**`wireless/ble.c`** — BLE HID over GATT

- Handles PC pairing & bonding
- Sends keyboard reports over HID Characteristic
- Listens for LED report (Caps Lock, Num Lock, etc.)

### ESB (Inter-Module 2.4GHz)

**`wireless/esb.c`** — Low-latency module sync

**Master (left) broadcasts every 5ms:**
```
[frame_id | seq | left_matrix | right_matrix (optional) | tenkey_matrix (optional)]
```

**Slaves (right, tenkey) listen and forward their matrix:**
```
[module_id | matrix_data]
```

**Sync Protocol:**
1. Master sends beacon every 1s (pairing window)
2. Slave responds with ACK + device ID
3. Established: Master polls every 5ms
4. Slave responds within 2ms (timeout = ESB_SLAVE → STANDALONE)

---

## 7. Layer System & Keymap

**`core/keymap.h`**

```c
#define NUM_LAYERS 4

typedef uint16_t keycode_t;

// Keycode ranges
#define KC_NORMAL(x)        (x)          // 0x00–0xFF (USB HID)
#define KC_LAYER(x)         (0x0100 + x) // Layer select
#define KC_RGB(x)           (0x0200 + x) // RGB control
#define KC_ENCODER(x)       (0x0300 + x) // Encoder events

// Keymap storage (in flash)
const keycode_t keymap[NUM_LAYERS][NUM_ROWS][NUM_COLS] = {
    // Layer 0: QWERTY
    [0] = {
        { KC_ESC,  KC_1,    KC_2,    ... },
        { KC_TAB,  KC_Q,    KC_W,    ... },
        { ... },
    },
    // Layer 1: Function
    [1] = { ... },
};

keycode_t keymap_get(uint8_t layer, uint8_t row, uint8_t col);
```

**`core/keymap.c`** — Keycode processing

```c
void process_keycode(keycode_t keycode, bool pressed) {
    if (KC_IS_NORMAL(keycode)) {
        // Standard HID: KC_A, KC_ENTER, etc.
        uint8_t hid_code = keycode & 0xFF;
        report_push_key(hid_code, pressed);
        
    } else if (KC_IS_LAYER(keycode)) {
        // Layer switch
        uint8_t layer = keycode & 0x0F;
        if (pressed) layer_set(layer);
        else layer_clear(layer);
        
    } else if (KC_IS_RGB(keycode)) {
        // RGB control
        if (!pressed) rgb_process(keycode);
        
    } else if (KC_IS_ENCODER(keycode)) {
        // Encoder events (handled separately)
        encoder_process(keycode);
    }
}
```

---

## 8. Configuration & Storage

**`config/eeprom.h`** — Per-module EEPROM settings

```c
typedef struct {
    uint16_t magic;              // Sanity check
    uint8_t brightness;          // 0–100
    uint8_t animation_type;      // Rainbow, breathing, etc.
    color_t underglow_color;     // RGB
    uint8_t encoder_sensitivity; // 1–10
    bool ble_enabled;
    bool esb_enabled;
    uint32_t ble_bond_count;     // Bonded device count
} eeprom_config_t;

void eeprom_read(eeprom_config_t *cfg);
void eeprom_write(const eeprom_config_t *cfg);
void eeprom_reset(void);
```

---

## 9. Power Management

**`core/power.c`** — Low-power modes & sleep

```c
typedef enum {
    PM_ACTIVE,      // Full scan + wireless
    PM_IDLE,        // Reduced scan, wireless active
    PM_SLEEP,       // Minimal scan, wireless sleep
    PM_SHUTDOWN     // Battery conservation
} power_mode_t;

void power_set_mode(power_mode_t mode);

// Auto-transition on idle (configurable)
#define IDLE_TIMEOUT_MS 300000  // 5 min → sleep
#define SLEEP_TIMEOUT_MS 600000 // 10 min → shutdown
```

**Power budgets:**
- Active (full RGB): ~200mA → 10 hours
- Idle (RGB off): ~50mA → 40 hours
- Sleep (matrix scan only): ~10mA → 200 hours

---

## 10. Testing & Debug

**`debug/uart.h`** — UART logging (for development)

```c
void uart_init(void);
void uart_printf(const char *fmt, ...);

#ifdef DEBUG
#define LOG(fmt, ...) uart_printf("[%s:%d] " fmt "\n", __FUNCTION__, __LINE__, ##__VA_ARGS__)
#else
#define LOG(fmt, ...)
#endif
```

**`debug/dfu.h`** — Device Firmware Update over BLE

```c
void dfu_init(void);
// Allows OTA updates without wired programmer
```

---

## 11. Build System

**`CMakeLists.txt`**

```cmake
cmake_minimum_required(VERSION 3.16)
project(ModularSplitKeyboard)

# nRF52840 SDK
set(NRF_SDK_PATH "/opt/nrf52-sdk")

# Module selection
if(NOT DEFINED MODULE)
    message(FATAL_ERROR "Define MODULE: LEFT, RIGHT, or TENKEY")
endif()

add_compile_definitions(MODULE_${MODULE})

# Source files
file(GLOB HAL_SOURCES "hal/*.c")
file(GLOB CORE_SOURCES "core/*.c")
file(GLOB WIRELESS_SOURCES "wireless/*.c")

add_executable(firmware.elf
    main.c
    ${HAL_SOURCES}
    ${CORE_SOURCES}
    ${WIRELESS_SOURCES}
)

target_include_directories(firmware.elf PUBLIC
    .
    hal/
    core/
    wireless/
)

# Linker script & flags per module
if(MODULE STREQUAL "LEFT")
    set(LINKER_SCRIPT "linker/nrf52840_left.ld")
elseif(MODULE STREQUAL "TENKEY")
    set(LINKER_SCRIPT "linker/nrf52840_tenkey.ld")
endif()

# Hex generation for flashing
add_custom_command(TARGET firmware.elf POST_BUILD
    COMMAND arm-none-eabi-objcopy -O ihex firmware.elf firmware.hex
)
```

**Build commands:**

```bash
# Left half
cmake -DMODULE=LEFT -B build_left && make -C build_left

# Right half
cmake -DMODULE=RIGHT -B build_right && make -C build_right

# Tenkey
cmake -DMODULE=TENKEY -B build_tenkey && make -C build_tenkey
```

---

## 12. Roadmap

### Phase 1 (v0.1) — Core
- [ ] Basic matrix scanning
- [ ] USB HID output
- [ ] BLE pairing + reporting
- [ ] ESB inter-module sync
- [ ] Hall dock detection
- [ ] Per-key RGB
- [ ] Encoder support
- [ ] OLED display (tenkey)

### Phase 2 (v0.2) — Polish
- [ ] Daisy-chain power management
- [ ] Layer support + hotswap
- [ ] Battery monitoring & reports
- [ ] Low-power sleep modes
- [ ] DFU firmware updates

### Phase 3 (v0.3) — Config App
- [ ] Desktop config tool (Electron)
- [ ] RGB animation editor
- [ ] Keymap remapping
- [ ] Firmware uploads via GUI

---

## 13. File Structure

```
firmware/
├── main.c                    # Entry point
├── CMakeLists.txt
├── hal/
│   ├── board.h
│   ├── matrix.c
│   ├── rgb.c
│   ├── battery.c
│   ├── hall.c
│   ├── wireless.c
│   ├── oled.c
│   ├── usb.c
│   └── uart.c (debug)
├── core/
│   ├── state.c
│   ├── scheduler.c
│   ├── matrix.c
│   ├── report.c
│   ├── keymap.c
│   ├── power.c
│   └── eeprom.c
├── wireless/
│   ├── ble.c
│   ├── esb.c
│   └── protocol.h
├── config/
│   └── (keymap headers, defaults)
├── debug/
│   ├── uart.c
│   └── dfu.c
└── linker/
    ├── nrf52840_left.ld
    ├── nrf52840_right.ld
    └── nrf52840_tenkey.ld
```

---

## 14. Key Design Decisions

1. **Unified firmware** → Single binary, compiled with MODULE flag
2. **Event-driven** → 1ms matrix, 5ms RGB, 10ms state machine
3. **ESB for speed** → 2.4GHz low-latency sync between halves
4. **BLE for PC** → Standard HID, pairing, battery reporting
5. **State machine** → Graceful fallback (USB → BLE → ESB → Standalone)
6. **Modular HAL** → Easy to swap implementations per module
7. **EEPROM config** → Per-module settings, persistent across boots

---

## Next Steps

1. **Implement HAL stubs** for nRF52840 SDK integration
2. **Test matrix scanning** with physical hardware
3. **Integrate Nordic BLE stack** (nRF5 SDK)
4. **Tune ESB timing** for <5ms round-trip
5. **RGB animation engine** (multiple effects)
6. **Battery profiling** under various modes
7. **Firmware bootloader** (DFU ready)
