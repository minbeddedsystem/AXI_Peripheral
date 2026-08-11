#ifndef SRC_AP_REACTIONTEST_H_
#define SRC_AP_REACTIONTEST_H_

#include "../driver/Button/Button.h"
#include "../driver/FND/FND.h"
#include "../driver/LED/LED.h"
#include "../driver/LCD/LCD.h"
#include "../HAL/I2C/I2C.h"

#define RT_IDLE_LED     5
#define RT_GO_LED       7

#define SLAVE_ADDR      0x41

typedef enum {
    RT_IDLE = 0,    
    RT_WAIT,      
    RT_GO,        
    RT_RESULT     
} RT_state_e;

void ReactionTest_Init(void);
void ReactionTest_Execute(void);
void ReactionTest_ControlState(void);
void ReactionTest_RunTime(void);
void ReactionTest_DispResult(void);
void ReactionTest_ControlLed(void);
void ReactionTest_IdleLed(void);
void ReactionTest_GoLed(void);

#endif
