// =====================================================================
// de10lite_top
// Wrapper khusus board Terasic DE10-Lite (MAX 10, 10M50DAF484C7G).
//
// Semua urusan board ada di sini, core tidak diubah sama sekali:
//   - clock 50 MHz dari pin MAX10_CLK1_50 (tanpa PLL)
//   - KEY aktif-rendah (0 = ditekan) dibalik menjadi aktif-tinggi
//   - reset synchronizer (reset masuk seketika, lepasnya sinkron clock)
//   - pemetaan 8 lampu ke LEDR
//
// Susunan LED (kiri -> kanan):
//   LEDR9 LEDR8 LEDR7 | LEDR6 | LEDR5 LEDR4 LEDR3 | LEDR2 | LEDR1 LEDR0
//   A_mrh A_kng A_hjo | mati  | B_mrh B_kng B_hjo | mati  | P_mrh P_hjo
//
// KEY0 = reset, KEY1 = tombol penyeberang.
// =====================================================================
module de10lite_top #(
    parameter int CLK_HZ = 50_000_000       // frekuensi MAX10_CLK1_50
) (
    input  logic       MAX10_CLK1_50,
    input  logic [1:0] KEY,                 // aktif-rendah
    output logic [9:0] LEDR                 // aktif-tinggi
);

    // -----------------------------------------------------------------
    // Reset synchronizer: KEY0 ditekan -> reset langsung aktif;
    // KEY0 dilepas -> reset baru lepas setelah 2 tepi clock
    // -----------------------------------------------------------------
    logic [1:0] rst_sync;
    logic       rst_n;

    always_ff @(posedge MAX10_CLK1_50 or negedge KEY[0]) begin
        if (!KEY[0]) rst_sync <= 2'b00;
        else         rst_sync <= {rst_sync[0], 1'b1};
    end

    assign rst_n = rst_sync[1];

    // -----------------------------------------------------------------
    // Core (sama persis dengan yang masuk LibreLane)
    // -----------------------------------------------------------------
    logic a_red, a_yellow, a_green;
    logic b_red, b_yellow, b_green;
    logic ped_red, ped_green;

    traffic_light_core #(
        .CLK_HZ    (CLK_HZ)
    ) u_core (
        .clk       (MAX10_CLK1_50),
        .rst_n     (rst_n),
        .ped_btn   (~KEY[1]),               // dibalik: 1 = ditekan
        .a_red     (a_red),
        .a_yellow  (a_yellow),
        .a_green   (a_green),
        .b_red     (b_red),
        .b_yellow  (b_yellow),
        .b_green   (b_green),
        .ped_red   (ped_red),
        .ped_green (ped_green)
    );

    // -----------------------------------------------------------------
    // Pemetaan lampu ke LED
    // -----------------------------------------------------------------
    assign LEDR = {a_red, a_yellow, a_green,  1'b0,
                   b_red, b_yellow, b_green,  1'b0,
                   ped_red, ped_green};

endmodule
