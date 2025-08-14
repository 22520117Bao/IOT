/*
 * Configuration file for the LightSensorLED application
 * This application reads light sensor data and displays it on LEDs
 */
configuration LightSensorLEDAppC {
}

implementation {
  // Basic components
  components MainC;
  components LightSensorLEDC as App;
  components LedsC;
  
  // Timer component for periodic readings
  components new TimerMilliC() as SensorTimer;
  
  // Light sensor component - the Hamamatsu S1087 PAR light sensor
  components new HamamatsuS1087ParC() as LightSensor;
  
  // Wiring components together
  App -> MainC.Boot;
  App.Leds -> LedsC;
  App.Timer -> SensorTimer;
  App.ReadLight -> LightSensor;
}