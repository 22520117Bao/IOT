#include "SenseToRadio.h"
#include "Timer.h"

module SenseToRadioC {
  uses {
    interface Boot;
    interface Timer<TMilli> as Timer0;
    interface Leds;
    interface Read<uint16_t> as Light;
    interface AMSend;
    interface SplitControl as AMControl;
    interface Packet;
  }
}
implementation {
  message_t pkt;
  bool busy = FALSE;

  event void Boot.booted() {
    call AMControl.start();
  }

  event void AMControl.startDone(error_t err) {
    if (err == SUCCESS) {
      call Timer0.startPeriodic(1000); // 1s
    }
  }

  event void AMControl.stopDone(error_t err) { }

  event void Timer0.fired() {
    if (!busy) {
      call Light.read();  // Đọc giá trị ánh sáng
    }
  }

  event void Light.readDone(error_t err, uint16_t lux) {
    if (err != SUCCESS) return;

    SenseToRadioMsg* datapkt = (SenseToRadioMsg*) call Packet.getPayload(&pkt, sizeof(SenseToRadioMsg));
    if (datapkt == NULL) return;

    datapkt->nodeid = TOS_NODE_ID;
    datapkt->value = lux;

    if (call AMSend.send(AM_BROADCAST_ADDR, &pkt, sizeof(SenseToRadioMsg)) == SUCCESS) {
      busy = TRUE;
      call Leds.led0Toggle();
    }
  }

  event void AMSend.sendDone(message_t* msg, error_t err) {
    busy = FALSE;
    if (err == SUCCESS) {
      call Leds.led1Toggle();  // Gửi thành công
    } else {
      call Leds.led2On();      // Gửi lỗi
    }
  }
}
