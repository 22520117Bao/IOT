configuration SenseToRadioAppC { }
implementation {
  components MainC, SenseToRadioC as App;
  components LedsC;
  components new TimerMilliC() as Timer0;
  components new AMSenderC(AM_SENSETORADIO);
  components ActiveMessageC;
  components new HamamatsuS10871TsrC() as LightSensor;

  App.Boot -> MainC.Boot;
  App.Timer0 -> Timer0;
  App.Leds -> LedsC;
  App.AMControl -> ActiveMessageC;
  App.AMSend -> AMSenderC;
  App.Packet -> AMSenderC;
  App.Light -> LightSensor;
}
