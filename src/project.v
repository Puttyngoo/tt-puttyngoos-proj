/*
 * Copyright (c) 2026 Puttyngoo
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// Unsigned 4x4 multiplier using a Dadda partial-product reduction tree.
// ui_in[3:0] is A, ui_in[7:4] is B, and uo_out is the 8-bit product.
module tt_um_puttyngoo_dadda4x4 (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  wire [3:0] a = ui_in[3:0];
  wire [3:0] b = ui_in[7:4];

  // Partial products. Subscripts identify the A and B bit positions.
  wire pp00 = a[0] & b[0];
  wire pp10 = a[1] & b[0];
  wire pp20 = a[2] & b[0];
  wire pp30 = a[3] & b[0];
  wire pp01 = a[0] & b[1];
  wire pp11 = a[1] & b[1];
  wire pp21 = a[2] & b[1];
  wire pp31 = a[3] & b[1];
  wire pp02 = a[0] & b[2];
  wire pp12 = a[1] & b[2];
  wire pp22 = a[2] & b[2];
  wire pp32 = a[3] & b[2];
  wire pp03 = a[0] & b[3];
  wire pp13 = a[1] & b[3];
  wire pp23 = a[2] & b[3];
  wire pp33 = a[3] & b[3];

  // Dadda stage with target column height 3 (the preceding target is 4).
  // Half adders compress columns 3 and 4.
  wire s3_d3 = pp30 ^ pp21;
  wire c3_d3 = pp30 & pp21;
  wire s4_d3 = pp31 ^ pp22;
  wire c4_d3 = pp31 & pp22;

  // Dadda stage with target column height 2.
  // Column 2: half adder.
  wire s2_d2 = pp20 ^ pp11;
  wire c2_d2 = pp20 & pp11;

  // Columns 3, 4, and 5: full adders. Carries move to the next
  // higher-weight product column.
  wire s3_d2 = s3_d3 ^ pp12 ^ pp03;
  wire c3_d2 = (s3_d3 & pp12) | (s3_d3 & pp03) | (pp12 & pp03);

  wire s4_d2 = s4_d3 ^ pp13 ^ c3_d3;
  wire c4_d2 = (s4_d3 & pp13) | (s4_d3 & c3_d3) | (pp13 & c3_d3);

  wire s5_d2 = pp32 ^ pp23 ^ c4_d3;
  wire c5_d2 = (pp32 & pp23) | (pp32 & c4_d3) | (pp23 & c4_d3);

  // The two remaining rows, followed by the final carry-propagate adder.
  wire [7:0] row_a = {1'b0, pp33, s5_d2, s4_d2, s3_d2, s2_d2, pp10, pp00};
  wire [7:0] row_b = {1'b0, c5_d2, c4_d2, c3_d2, c2_d2, pp02, pp01, 1'b0};

  assign uo_out  = row_a + row_b;
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  // This is a combinational multiplier; these interface signals are unused.
  wire _unused = &{uio_in, ena, clk, rst_n, 1'b0};

endmodule

`default_nettype wire
