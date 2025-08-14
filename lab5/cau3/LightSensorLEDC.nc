/*
 * Implementation module for LightSensorLED application
 * Reads light sensor values and displays on LEDs according to thresholds
 */
module LightSensorLEDC {
  uses {
    interface Boot;
    interface Leds;
    interface Timer<TMilli> as Timer;
    interface Read<uint16_t> as ReadLight;
  }
}

implementation {
  // Thresholds for light levels (raw sensor values)
  // These thresholds may need adjustment for your environment
  #define HIGH_THRESHOLD 900  // High light level
  #define LOW_THRESHOLD 200   // Low light level
  
  event void Boot.booted() {
    // Turn on LED0 to indicate boot
    call Leds.set(0);
    call Leds.led0On();
    
    // Start a periodic timer to read the sensor
    call Timer.startPeriodic(1000); // Read every second
  }
  
  event void Timer.fired() {
    // Show timer firing with LED0 toggle
    call Leds.led0Toggle();
    
    // Request a sensor reading when the timer fires
    call ReadLight.read();
  }
  
  event void ReadLight.readDone(error_t result, uint16_t val) {
    if (result == SUCCESS) {
      // Turn off LEDs 1 and 2 first
      call Leds.led1Off();
      call Leds.led2Off();
      
      // Set LEDs based on light level thresholds
      if (val > HIGH_THRESHOLD) {
        call Leds.led1On();          // Yellow LED for bright light
      } else if (val < LOW_THRESHOLD) {
        call Leds.led2On();          // Green LED for low light
      } else {
        // Both LED1 and LED2 on for medium light
        call Leds.led1On();
        call Leds.led2On();
      }
    }
  }
}