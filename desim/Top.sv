// =====================================================================
// Top (DESim)
// Wrapper untuk emulator DESim, yang meniru board DE1-SoC.
//
// - Port mengikuti testbench DESim: CLOCK_50, KEY, LEDR, dan VGA.
// - KEY aktif-rendah seperti board asli:
//     KEY0 = reset, KEY1 = tombol penyeberang
// - Core tidak diubah. Yang beda hanya CLK_HZ:
//     DESim membatasi simulasi 100 us per 1 detik nyata.
//     100 us / 20 ns (periode CLOCK_50) = 5.000 siklus per detik nyata,
//     jadi CLK_HZ = 5.000 membuat 1 "detik" lampu = 1 detik nyata.
//
// Output:
//   1) LEDR (semua LED DESim berwarna merah, posisi = arti lampu)
//      LEDR9 LEDR8 LEDR7 | LEDR6 | LEDR5 LEDR4 LEDR3 | LEDR2 | LEDR1 LEDR0
//      A_mrh A_kng A_hjo | mati  | B_mrh B_kng B_hjo | mati  | P_mrh P_hjo
//   2) VGA 160x120: lampu digambar dengan warna asli
//      kolom kiri = Jalan A, tengah = Jalan B, kanan = pejalan kaki
// =====================================================================
module Top #(
    parameter int CLK_HZ = 35_000           // siklus simulasi per 1 detik nyata
) (
    input  logic       CLOCK_50,
    input  logic [3:0] KEY,                 // aktif-rendah
    output logic [9:0] LEDR,                // aktif-tinggi

    output logic [7:0] VGA_X,               // kolom piksel (0..159)
    output logic [6:0] VGA_Y,               // baris piksel (0..119)
    output logic [2:0] VGA_COLOR,           // {R, G, B}
    output logic       plot                 // 1 = gambar piksel ini
);

    // -----------------------------------------------------------------
    // Reset synchronizer: KEY0 ditekan -> reset langsung aktif;
    // KEY0 dilepas -> reset baru lepas setelah 2 tepi clock
    // -----------------------------------------------------------------
    logic [1:0] rst_sync;
    logic       rst_n;

    always_ff @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0]) rst_sync <= 2'b00;
        else         rst_sync <= {rst_sync[0], 1'b1};
    end

    assign rst_n = rst_sync[1];

    // -----------------------------------------------------------------
    // Core (sama persis dengan yang dipakai di FPGA dan LibreLane)
    // -----------------------------------------------------------------
    logic a_red, a_yellow, a_green;
    logic b_red, b_yellow, b_green;
    logic ped_red, ped_green;

    traffic_light_core #(
        .CLK_HZ    (CLK_HZ)
    ) u_core (
        .clk       (CLOCK_50),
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
    // Output 1: LED
    // -----------------------------------------------------------------
    assign LEDR = {a_red, a_yellow, a_green,  1'b0,
                   b_red, b_yellow, b_green,  1'b0,
                   ped_red, ped_green};

    // -----------------------------------------------------------------
    // Output 2: VGA
    // 8 lampu, tiap lampu kotak 12x12 piksel: bingkai putih, isi
    // berwarna kalau menyala dan hitam kalau mati. Semua kotak hanya
    // digambar ulang saat ada lampu yang berubah, supaya simulasi
    // tidak diperlambat oleh pengiriman piksel terus-menerus.
    // -----------------------------------------------------------------
    localparam logic [2:0] C_BLACK  = 3'b000;
    localparam logic [2:0] C_RED    = 3'b100;
    localparam logic [2:0] C_YELLOW = 3'b110;
    localparam logic [2:0] C_GREEN  = 3'b010;
    localparam logic [2:0] C_WHITE  = 3'b111;

    // urutan lampu 0..7: A merah, A kuning, A hijau, B merah, B kuning,
    //                    B hijau, P merah, P hijau
    logic [7:0] lamps;                      // lampu menyala sekarang
    logic [7:0] snap;                       // lampu yang sedang/terakhir digambar
    logic       busy;                       // sedang menggambar ulang
    logic [2:0] idx;                        // nomor lampu yang digambar
    logic [3:0] dx, dy;                     // posisi piksel di dalam kotak

    assign lamps = {a_red, a_yellow, a_green, b_red, b_yellow, b_green,
                    ped_red, ped_green};

    always_ff @(posedge CLOCK_50 or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 1'b1;                   // setelah reset: gambar sekali
            snap <= 8'h00;
            idx  <= '0;
            dx   <= '0;
            dy   <= '0;
        end else if (!busy) begin
            if (lamps != snap) begin        // ada lampu berubah: mulai gambar
                busy <= 1'b1;
                snap <= lamps;
                idx  <= '0;
                dx   <= '0;
                dy   <= '0;
            end
        end else begin                      // maju 1 piksel per siklus
            if (idx == 3'd0 && dx == 4'd0 && dy == 4'd0)
                snap <= lamps;              // ambil kondisi lampu terbaru
            if (dx != 4'd11) begin
                dx <= dx + 1'b1;
            end else begin
                dx <= '0;
                if (dy != 4'd11) begin
                    dy <= dy + 1'b1;
                end else begin
                    dy <= '0;
                    if (idx == 3'd7) busy <= 1'b0;
                    else             idx  <= idx + 1'b1;
                end
            end
        end
    end

    // Posisi kiri-atas dan warna tiap lampu
    logic [7:0] base_x;
    logic [6:0] base_y;
    logic [2:0] warna;
    logic       nyala;
    logic       bingkai;

    always_comb begin
        case (idx)
            3'd0:    begin base_x = 8'd24;  base_y = 7'd20; warna = C_RED;    end
            3'd1:    begin base_x = 8'd24;  base_y = 7'd36; warna = C_YELLOW; end
            3'd2:    begin base_x = 8'd24;  base_y = 7'd52; warna = C_GREEN;  end
            3'd3:    begin base_x = 8'd74;  base_y = 7'd20; warna = C_RED;    end
            3'd4:    begin base_x = 8'd74;  base_y = 7'd36; warna = C_YELLOW; end
            3'd5:    begin base_x = 8'd74;  base_y = 7'd52; warna = C_GREEN;  end
            3'd6:    begin base_x = 8'd124; base_y = 7'd20; warna = C_RED;    end
            default: begin base_x = 8'd124; base_y = 7'd36; warna = C_GREEN;  end
        endcase
    end

    assign nyala   = snap[3'd7 - idx];
    assign bingkai = (dx == 4'd0) || (dx == 4'd11) || (dy == 4'd0) || (dy == 4'd11);

    assign VGA_X     = base_x + {4'd0, dx};
    assign VGA_Y     = base_y + {3'd0, dy};
    assign VGA_COLOR = bingkai ? C_WHITE : (nyala ? warna : C_BLACK);
    assign plot      = busy;

    // KEY2 dan KEY3 tidak dipakai
    logic unused;
    assign unused = &{1'b0, KEY[3:2]};

endmodule
