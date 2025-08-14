/*
 * Implementation module for LightSensorLED application
 * Reads light sensor values and displays on LEDs according to thresholds
 */
module LightSensorLEDC {
  uses {
    interface Boot;
    interface Leds;
    interface Timer<TMilli> as Timer;
    interface Read<uint16_t> as Read;
  }
}

implementation {
  // Thresholds for light levels (in raw sensor values)
  // Note: These thresholds may need adjustment based on actual sensor behavior
  #define HIGH_THRESHOLD 900  // Corresponds roughly to 1000 lux
  #define LOW_THRESHOLD 200   // Corresponds roughly to 100 lux
  
  event void Boot.booted() {
    // Start a periodic timer to read the sensor
    call Timer.startPeriodic(1000); // Read every second
  }
  
  event void Timer.fired() {
    // Request a sensor reading when the timer fires
    call Read.read();
  }
  
  event void Read.readDone(error_t result, uint16_t val) {
    if (result == SUCCESS) {
      // Turn off all LEDs first
      call Leds.set(0);
      
      // Set LEDs based on light level thresholds
      if (val > HIGH_THRESHOLD) {
        call Leds.led0On();          // Red LED for bright light
      } else if (val >= LOW_THRESHOLD && val <= HIGH_THRESHOLD) {
        call Leds.led1On();          // Yellow LED for medium light
      } else {
        call Leds.led2On();          // Green LED for low light
      }
    }
  }
}