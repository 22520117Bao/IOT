#include <Timer.h>
#include "BlinkToRadio.h"

module BlinkToRadioC {
  uses interface Boot;
  uses interface Leds;
  uses interface Timer<TMilli> as Timer0;
  uses interface Timer<TMilli> as SenseTimer;
  uses interface Packet;
  uses interface AMPacket;
  uses interface AMSend;
  uses interface Receive;
  uses interface SplitControl as AMControl;
  uses interface Read<uint16_t> as LightRead;
}
implementation {

  uint16_t lux = 0;
  message_t pkt;
  bool busy = FALSE;

  // Scale light sensor reading (typically 0-1023) to LED display (0-7)
  void displayLightOnLeds(uint16_t lightReading) {
    uint8_t scaledValue = lightReading >> 7; // Scale down to 0-7 range
    
    // Set each LED based on light intensity threshold
    if (scaledValue & 0x01)
      call Leds.led0On();
    else 
      call Leds.led0Off();
    
    if (scaledValue & 0x02)
      call Leds.led1On();
    else
      call Leds.led1Off();
    
    if (scaledValue & 0x04)
      call Leds.led2On();
    else
      call Leds.led2Off();
  }

  event void Boot.booted() {
    call AMControl.start();
  }

  event void AMControl.startDone(error_t err) {
    if (err == SUCCESS) {
      call Timer0.startPeriodic(TIMER_PERIOD_MILLI);
      call SenseTimer.startPeriodic(500); // Read sensor every 500ms
    } else {
      call AMControl.start(); // retry
    }
  }

  event void AMControl.stopDone(error_t err) {
    // no-op
  }

  event void SenseTimer.fired() {
    // Request a light sensor reading
    call LightRead.read();
  }

  event void LightRead.readDone(error_t result, uint16_t val) {
    if (result == SUCCESS) {
      lux = val;
      // Update LEDs based on our own light reading
      displayLightOnLeds(lux);
    }
  }

  event void Timer0.fired() {
    if (!busy) {
      SenseToRadioMsg* datapkt =
        (SenseToRadioMsg*)(call Packet.getPayload(&pkt, sizeof(SenseToRadioMsg)));

      if (datapkt == NULL) {
        return;
      }

      datapkt->nodeid = TOS_NODE_ID;
      datapkt->value = lux; // send actual light sensor reading

      if (call AMSend.send(AM_BROADCAST_ADDR, &pkt, sizeof(SenseToRadioMsg)) == SUCCESS) {
        busy = TRUE;
      }
    }
  }

  event void AMSend.sendDone(message_t* msg, error_t err) {
    if (&pkt == msg) {
      busy = FALSE;
    }
  }

  event message_t* Receive.receive(message_t* msg, void* payload, uint8_t len) {
    if (len == sizeof(SenseToRadioMsg)) {
      SenseToRadioMsg* rx = (SenseToRadioMsg*)payload;
      
      // If this is the base station (node ID 0), display received light values
      if (TOS_NODE_ID == 0) {
        displayLightOnLeds(rx->value);
      }
    }
    return msg;
  }
}
