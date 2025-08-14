#include <Timer.h>
#include "BlinkToRadio.h"
configuration BlinkToRadioAppC {
}

implementation {
  components MainC;
  components LedsC;
  components BlinkToRadioC as App;
  components new TimerMilliC() as Timer0;
  components ActiveMessageC;
  components new AMSenderC(AM_BLINKTORADIO);
  components new AMReceiverC(AM_BLINKTORADIO);
  components new Msp430InternalTemperatureC() as TempSensor;

  App.Boot -> MainC.Boot;
  App.Leds -> LedsC;
  App.Timer0 -> Timer0.Timer;
  App.Packet -> AMSenderC.Packet;
  App.AMPacket -> AMSenderC.AMPacket;
  App.AMControl -> ActiveMessageC.SplitControl;
  App.AMSend -> AMSenderC.AMSend;
  App.Receive -> AMReceiverC.Receive;
  App.ReadSensor -> TempSensor.Read;   // kết nối ReadSensor trong BlinkToRadioC với TempSensor
}





