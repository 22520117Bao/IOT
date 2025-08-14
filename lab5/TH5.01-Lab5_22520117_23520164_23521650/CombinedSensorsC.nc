/**
 * Combined Light and Temperature Sensor Application
 * Reads both light and temperature sensors and displays status via LEDs
 * Sends data to terminal using printf
 */
#define NEW_PRINTF_SEMANTICS
#include "printf.h"

module CombinedSensorsC {
  uses {
    interface Boot;
    interface Leds;
    interface Timer<TMilli> as Timer;
    interface Read<uint16_t> as LightRead;
    interface Read<uint16_t> as TempRead;
  }
}

implementation {
  // Light sensor thresholds
  #define HIGH_THRESHOLD 900   // Bright light
  #define LOW_THRESHOLD 200    // Low light
  
  // Temperature thresholds (raw ADC values)
  #define TEMP_LOW_RAW  6360   // 24°C
  #define TEMP_MED_RAW  6560   // 26°C
  #define TEMP_HIGH_RAW 6760   // 28°C
  
  // Sampling periods
  #define LIGHT_SAMPLE_PERIOD 1000    // 1 second for light
  #define TEMP_SAMPLE_PERIOD 2000     // 2 seconds for temperature
  
  // State variables
  uint16_t lastLightValue = 0;
  uint16_t lastTempValue = 0;
  
  // Variables for temperature calculation
  float actualTemperature = 0.0;
  
  // Forward declaration of helper function
  void updateDisplay();
  
  event void Boot.booted() {
    // Initialize all LEDs to off
    call Leds.set(0);
    
    // Print header
    printf("Starting Combined Sensors Application\n");
    printf("Time(ms),Light(raw),Temp(raw),Temp(C)\n");
    printfflush();
    
    // Start timer for sensor readings
    call Timer.startPeriodic(LIGHT_SAMPLE_PERIOD);
  }
  
  event void Timer.fired() {
    static uint8_t counter = 0;
    
    // Alternate between reading light and temperature
    if (counter % 2 == 0) {
      call LightRead.read();  // Read light on even counts
    } else {
      call TempRead.read();   // Read temperature on odd counts
    }
    
    counter++;
  }
  
  event void LightRead.readDone(error_t result, uint16_t val) {
    if (result == SUCCESS) {
      lastLightValue = val;
      updateDisplay();
      
      // Print light sensor data
      printf("%lu,L,%u,-\n", call Timer.getNow(), lastLightValue);
      printfflush();
    } else {
      // Error - flash LED0
      call Leds.led0Toggle();
      printf("Light sensor read error!\n");
      printfflush();
    }
  }
  
  event void TempRead.readDone(error_t result, uint16_t val) {
    if (result == SUCCESS) {
      lastTempValue = val;
      
      // Convert raw temperature to Celsius
      // SHT11 sensor conversion formula
      actualTemperature = -39.60 + 0.01 * lastTempValue;
      
      updateDisplay();
      
      // Print temperature sensor data
      printf("%lu,T,%u,%.2f\n", call Timer.getNow(), lastTempValue, actualTemperature);
      printfflush();
    } else {
      // Error - flash LED1
      call Leds.led1Toggle();
      printf("Temperature sensor read error!\n");
      printfflush();
    }
  }
  
  // Helper function to update LED display based on both sensors
  void updateDisplay() {
    // First turn all LEDs off
    call Leds.set(0);
    
    // Display temperature status on LED0 and LED1
    if (lastTempValue > TEMP_HIGH_RAW) {
      call Leds.led0On();  // Red LED for high temp
      call Leds.led1On();  // Additional indication
    } else if (lastTempValue > TEMP_MED_RAW) {
      call Leds.led0On();  // Red LED for medium temp
    } else if (lastTempValue > TEMP_LOW_RAW) {
      call Leds.led1On();  // Green LED for low temp
    }
    
    // Display light status on LED2
    if (lastLightValue > HIGH_THRESHOLD) {
      call Leds.led2On();  // Blue LED for bright light
    } else if (lastLightValue >= LOW_THRESHOLD) {
      // Blink LED2 for medium light
      if ((lastLightValue / 100) % 2 == 0) {
        call Leds.led2On();
      } else {
        call Leds.led2Off();
      }
    }
    // LED2 remains off for low light
  }
}