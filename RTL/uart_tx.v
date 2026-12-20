`timescale 1ns / 1ps

module uart_tx(

    input  wire clk,
    input  wire rst,

    input  wire baud_tick,

    input  wire [7:0] tx_data,
    input  wire tx_start,

    output reg tx,
    output reg tx_busy

);

//====================================================
// State Encoding
//====================================================

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

reg [1:0] state;

//====================================================
// Registers
//====================================================

reg [7:0] shift_reg;
reg [2:0] bit_index;

//====================================================
// UART Transmitter FSM
//====================================================

always @(posedge clk or posedge rst)
begin

    if(rst)
    begin

        state     <= IDLE;
        tx        <= 1'b1;      // UART idle state
        tx_busy   <= 1'b0;
        shift_reg <= 8'd0;
        bit_index <= 3'd0;

    end

    else
    begin

        case(state)

        //------------------------------------------------
        // Idle State
        //------------------------------------------------

        IDLE:
        begin

            tx <= 1'b1;
            tx_busy <= 1'b0;

            if(tx_start)
            begin
                shift_reg <= tx_data;
                bit_index <= 3'd0;
                tx_busy <= 1'b1;
                state <= START;
            end

        end

        //------------------------------------------------
        // Start Bit
        //------------------------------------------------

        START:
        begin

            if(baud_tick)
            begin
                tx <= 1'b0;
                state <= DATA;
            end

        end

        //------------------------------------------------
        // Data Bits
        //------------------------------------------------

        DATA:
        begin

            if(baud_tick)
            begin

                tx <= shift_reg[bit_index];

                if(bit_index == 3'd7)
                    state <= STOP;
                else
                    bit_index <= bit_index + 1'b1;

            end

        end

        //------------------------------------------------
        // Stop Bit
        //------------------------------------------------

        STOP:
        begin

            if(baud_tick)
            begin

                tx <= 1'b1;
                tx_busy <= 1'b0;
                state <= IDLE;

            end

        end

        default:
        begin

            state <= IDLE;

        end

        endcase

    end

end

endmodule