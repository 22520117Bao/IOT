/**
 * Configuration file for Combined Light and Temperature Sensor Application
 * Connects components together with appropriate interfaces.
 */
#define NEW_PRINTF_SEMANTICS
#include "printf.h"

configuration CombinedSensorsAppC {
}
implementation {
  // Basic components
  components MainC, CombinedSensorsC as App;
  components LedsC;
  components new TimerMilliC();
  
  // Serial communication components for printf
  components PrintfC;
  components SerialStartC;
  
  // Light sensor components
  components new HamamatsuS10871TsrC() as LightSensor;
  
  // Temperature sensor components
  components new SensirionSht11C() as TempSensor;
  
  // Connect interfaces
  App.Boot -> MainC.Boot;
  App.Leds -> LedsC;
  App.Timer -> TimerMilliC;
  
  // Connect sensor read interfaces
  App.LightRead -> LightSensor.Read;
  App.TempRead -> TempSensor.Temperature;
}