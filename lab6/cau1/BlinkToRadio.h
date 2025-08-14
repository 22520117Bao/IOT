#ifndef BLINK_TO_RADIO_H
#define BLINK_TO_RADIO_H

enum {
  AM_BLINKTORADIO = 3,
  TIMER_PERIOD_MILLI = 1000
};

typedef nx_struct SenseToRadioMsg {
  nx_uint16_t nodeid;
  nx_uint16_t value;
} SenseToRadioMsg;

#endif
