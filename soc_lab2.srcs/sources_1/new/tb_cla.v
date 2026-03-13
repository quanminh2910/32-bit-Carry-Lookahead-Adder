`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2025 10:09:22 PM
// Design Name: 
// Module Name: tb_cla
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module tb_cla;

  // DUT inputs
  reg  [31:0] a;
  reg  [31:0] b;
  reg         cin;

  // DUT outputs
  wire [31:0] sum;

  // Instantiate your CLA
  cla dut (
    .a   (a),
    .b   (b),
    .cin (cin),
    .sum (sum)
  );

  // For reference result
  reg  [32:0] expected;   // 33 bits to hold carry-out
  integer     i;
  integer     errors = 0;

  // Small task to apply one test vector and check result
  task run_case;
    input [31:0] ta;
    input [31:0] tb;
    input        tcin;
  begin
    a   = ta;
    b   = tb;
    cin = tcin;

    #1; // wait 1 time unit for combinational logic to settle

    expected = ta + tb + tcin;

    if (sum !== expected[31:0]) begin
      errors = errors + 1;
      $display("ERROR: a=%h b=%h cin=%b  sum=%h  expected=%h",
               ta, tb, tcin, sum, expected[31:0]);
    end else begin
      $display("OK   : a=%h b=%h cin=%b  sum=%h",
               ta, tb, tcin, sum);
    end
  end
  endtask

  initial begin
    $display("==== Starting CLA testbench ====");

    // Some directed test cases
    run_case(32'h00000000, 32'h00000000, 1'b0);
    run_case(32'h00000000, 32'h00000000, 1'b1);
    run_case(32'h00000001, 32'h00000001, 1'b0);
    run_case(32'h00000001, 32'h00000001, 1'b1);
    run_case(32'hFFFFFFFF, 32'h00000001, 1'b0);
    run_case(32'h7FFFFFFF, 32'h00000001, 1'b0);
    run_case(32'hAAAAAAAA, 32'h55555555, 1'b0);
    run_case(32'h12345678, 32'h87654321, 1'b1);

    // Random tests
    for (i = 0; i < 100; i = i + 1) begin
      run_case($random, $random, $random & 1'b1);
    end

    $display("==== Testbench finished, errors = %0d ====", errors);
    $finish;
  end

endmodule

