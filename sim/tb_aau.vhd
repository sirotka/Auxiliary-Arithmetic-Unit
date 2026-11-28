----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 11/16/2026 12:10:47 AM
-- Design Name:
-- Module Name: tb_aau - Behavioral
-- Project Name:
-- Target Devices:
-- Tool Versions:
-- Description:
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_aau is
end tb_aau;

architecture Behavioral of tb_aau is

    constant c_CLK_per   : time := 10 ns;
    constant c_SCLK_1M   : time := 1 us;
    constant c_SCLK_100K : time := 10 us;
    constant c_SCLK_10K  : time := 100 us;
    constant c_DATA_W    : natural := 16;

    type t_SPI_MOSI is record
        SCLK : std_logic;
        CS_b : std_logic;
        MOSI : std_logic;
    end record;

    type t_SPI_MISO is record
        MISO : std_logic;
    end record;

    signal run_clk_gen : std_logic := '0';
    signal clk         : std_logic := '0';
    signal rst         : std_logic := '0';

    signal dut_mosi : t_SPI_MOSI;
    signal dut_miso : t_SPI_MISO;


    procedure reset_dut(
        signal rst_sig : out std_logic
    ) is
    begin
        rst_sig <= '1';
        wait for 10*c_CLK_per;

        rst_sig <= '0';
        wait for 10*c_CLK_per;
    end procedure;


    procedure send_frame(
        constant data_in    : in integer;
        constant sclk_per   : in time;
        variable data_out   : out integer;
        signal spi_mosi     : out t_SPI_MOSI;
        signal spi_miso     : in t_SPI_MISO
    ) is

        variable data2send : std_logic_vector(c_DATA_W-1 downto 0);
        variable data_rcv  : std_logic_vector(c_DATA_W-1 downto 0);

    begin

        data2send := std_logic_vector(to_signed(data_in, c_DATA_W));
        data_rcv := (others => '0');

        spi_mosi.CS_b <= '0';

        for idx in 0 to c_DATA_W-1 loop

            wait for sclk_per/2;

            spi_mosi.SCLK <= '0';
            spi_mosi.MOSI <= data2send(idx);

            wait for sclk_per/2;

            spi_mosi.SCLK <= '1';
            data_rcv(idx) := spi_miso.MISO;

        end loop;

        wait for sclk_per/2;

        spi_mosi.CS_b <= '1';

        data_out := to_integer(signed(data_rcv));

    end procedure;


    procedure send_frame_bits(
        constant data_in    : in integer;
        constant bit_count  : in natural;
        constant sclk_per   : in time;
        variable data_out   : out integer;
        signal spi_mosi     : out t_SPI_MOSI;
        signal spi_miso     : in t_SPI_MISO
    ) is

        variable data2send : std_logic_vector(c_DATA_W-1 downto 0);
        variable data_rcv  : std_logic_vector(c_DATA_W-1 downto 0);

    begin

        data2send := std_logic_vector(to_signed(data_in, c_DATA_W));
        data_rcv := (others => '0');

        spi_mosi.CS_b <= '0';

        for idx in 0 to bit_count-1 loop

            wait for sclk_per/2;

            spi_mosi.SCLK <= '0';

            if idx < c_DATA_W then
                spi_mosi.MOSI <= data2send(idx);
            else
                spi_mosi.MOSI <= '0';
            end if;

            wait for sclk_per/2;

            spi_mosi.SCLK <= '1';

            if idx < c_DATA_W then
                data_rcv(idx) := spi_miso.MISO;
            end if;

        end loop;

        wait for sclk_per/2;

        spi_mosi.CS_b <= '1';

        data_out := to_integer(signed(data_rcv));

    end procedure;


    procedure test_operation(
        constant test_name    : in string;
        constant operand1     : in integer;
        constant operand2     : in integer;
        constant expected_sum : in integer;
        constant expected_mul : in integer;
        constant sclk_per     : in time;
        signal rst_sig        : out std_logic;
        signal spi_mosi       : out t_SPI_MOSI;
        signal spi_miso       : in t_SPI_MISO
    ) is

        variable tmp1    : integer;
        variable tmp2    : integer;
        variable sum_res : integer;
        variable mul_res : integer;

    begin

        reset_dut(rst_sig);

        send_frame(
            operand1,
            sclk_per,
            tmp1,
            spi_mosi,
            spi_miso
        );

        wait for sclk_per*2;

        send_frame(
            operand2,
            sclk_per,
            tmp2,
            spi_mosi,
            spi_miso
        );

        wait for sclk_per*2;

        send_frame(
            0,
            sclk_per,
            sum_res,
            spi_mosi,
            spi_miso
        );

        wait for sclk_per*2;

        send_frame(
            0,
            sclk_per,
            mul_res,
            spi_mosi,
            spi_miso
        );

        wait for sclk_per*2;

        report test_name & " sum: " & integer'image(sum_res);
        report test_name & " mul: " & integer'image(mul_res);

        if sum_res /= expected_sum then
            report test_name & " SUM ERROR" severity error;
        else
            report test_name & " SUM OK" severity note;
        end if;

        if mul_res /= expected_mul then
            report test_name & " MUL ERROR" severity error;
        else
            report test_name & " MUL OK" severity note;
        end if;

    end procedure;


    procedure test_invalid_frame(
        constant test_name    : in string;
        constant invalid_bits : in natural;
        signal rst_sig        : out std_logic;
        signal spi_mosi       : out t_SPI_MOSI;
        signal spi_miso       : in t_SPI_MISO
    ) is

        variable tmp               : integer;
        variable after_invalid_res : integer;
        variable sum_res           : integer;
        variable mul_res           : integer;

    begin

        reset_dut(rst_sig);

        send_frame(
            512,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame_bits(
            -256,
            invalid_bits,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            256,
            c_SCLK_1M,
            after_invalid_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            512,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            0,
            c_SCLK_1M,
            sum_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            0,
            c_SCLK_1M,
            mul_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        if after_invalid_res /= 0 then
            report test_name & " INVALID FRAME ERROR" severity error;
        else
            report test_name & " INVALID FRAME OK" severity note;
        end if;

        if sum_res /= 768 then
            report test_name & " SUM ERROR" severity error;
        else
            report test_name & " SUM OK" severity note;
        end if;

        if mul_res /= 512 then
            report test_name & " MUL ERROR" severity error;
        else
            report test_name & " MUL OK" severity note;
        end if;

    end procedure;


    procedure test_timeout(
        signal rst_sig  : out std_logic;
        signal spi_mosi : out t_SPI_MOSI;
        signal spi_miso : in t_SPI_MISO
    ) is

        variable tmp         : integer;
        variable after_wait  : integer;
        variable sum_res     : integer;
        variable mul_res     : integer;

    begin

        reset_dut(rst_sig);

        send_frame(
            512,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        wait for 1100 us;

        send_frame(
            256,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            512,
            c_SCLK_1M,
            after_wait,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            0,
            c_SCLK_1M,
            sum_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            0,
            c_SCLK_1M,
            mul_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        if after_wait /= 0 then
            report "TC_TIMEOUT TIMEOUT ERROR" severity error;
        else
            report "TC_TIMEOUT TIMEOUT OK" severity note;
        end if;

        if sum_res /= 768 then
            report "TC_TIMEOUT SUM ERROR" severity error;
        else
            report "TC_TIMEOUT SUM OK" severity note;
        end if;

        if mul_res /= 512 then
            report "TC_TIMEOUT MUL ERROR" severity error;
        else
            report "TC_TIMEOUT MUL OK" severity note;
        end if;

    end procedure;


    procedure test_timeout_boundary(
        constant test_name    : in string;
        constant frame_gap    : in time;
        constant expect_valid : in boolean;
        signal rst_sig        : out std_logic;
        signal spi_mosi       : out t_SPI_MOSI;
        signal spi_miso       : in t_SPI_MISO
    ) is

        variable tmp          : integer;
        variable after_wait   : integer;
        variable sum_res      : integer;
        variable mul_res      : integer;
        variable expected_sum : integer;
        variable expected_mul : integer;

    begin

        reset_dut(rst_sig);

        send_frame(
            512,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        -- gap between the end of frame 1 and the start of frame 2
        wait for frame_gap;

        send_frame(
            256,
            c_SCLK_1M,
            tmp,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        if expect_valid then

            expected_sum := 768;
            expected_mul := 512;

        else

            -- the late frame must become the first frame of a new packet
            send_frame(
                768,
                c_SCLK_1M,
                after_wait,
                spi_mosi,
                spi_miso
            );

            wait for c_SCLK_1M*2;

            if after_wait /= 0 then
                report test_name & " TIMEOUT ERROR: expected 0, got "
                    & integer'image(after_wait) severity error;
            else
                report test_name & " TIMEOUT OK" severity note;
            end if;

            expected_sum := 1024;
            expected_mul := 768;

        end if;

        send_frame(
            0,
            c_SCLK_1M,
            sum_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        send_frame(
            0,
            c_SCLK_1M,
            mul_res,
            spi_mosi,
            spi_miso
        );

        wait for c_SCLK_1M*2;

        if sum_res /= expected_sum then
            report test_name & " SUM ERROR: expected "
                & integer'image(expected_sum) & ", got "
                & integer'image(sum_res) severity error;
        else
            report test_name & " SUM OK" severity note;
        end if;

        if mul_res /= expected_mul then
            report test_name & " MUL ERROR: expected "
                & integer'image(expected_mul) & ", got "
                & integer'image(mul_res) severity error;
        else
            report test_name & " MUL OK" severity note;
        end if;

    end procedure;


begin

    i_dut : entity work.top_aau(structural)
        port map (
            clk    => clk,
            rst_in => rst,
            SCLK   => dut_mosi.SCLK,
            CS_b   => dut_mosi.CS_b,
            MOSI   => dut_mosi.MOSI,
            MISO   => dut_miso.MISO
        );


    p_clk_bfm : process
    begin

        if run_clk_gen = '1' then

            clk <= '0';
            wait for c_CLK_per/2;

            clk <= '1';
            wait for c_CLK_per/2;

        else

            wait until run_clk_gen = '1';

        end if;

    end process;


    p_stimuli : process
    begin

        dut_mosi.CS_b <= '1';
        dut_mosi.SCLK <= '1';
        dut_mosi.MOSI <= '0';

        run_clk_gen <= '1';


        test_operation(
            "TC_BASIC",
            512,
            768,
            1280,
            1536,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_NEGATIVE",
            -512,
            768,
            256,
            -1536,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_FLOOR",
            300,
            -200,
            100,
            -235,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_POS_SAT",
            25600,
            25600,
            32767,
            32767,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_NEG_SUM_SAT",
            -25600,
            -25600,
            -32768,
            32767,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_NEG_MUL_SAT",
            -25600,
            25600,
            0,
            -32768,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_SPI_1MHZ",
            512,
            768,
            1280,
            1536,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_SPI_100KHZ",
            512,
            768,
            1280,
            1536,
            c_SCLK_100K,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_SPI_10KHZ",
            512,
            768,
            1280,
            1536,
            c_SCLK_10K,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_LSB_FIRST",
            4660,
            165,
            4825,
            3003,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_operation(
            "TC_PACKET_ORDER",
            256,
            512,
            768,
            512,
            c_SCLK_1M,
            rst,
            dut_mosi,
            dut_miso
        );


        test_invalid_frame(
            "TC_SHORT_FRAME",
            15,
            rst,
            dut_mosi,
            dut_miso
        );


        test_invalid_frame(
            "TC_LONG_FRAME",
            17,
            rst,
            dut_mosi,
            dut_miso
        );


        test_timeout(
            rst,
            dut_mosi,
            dut_miso
        );


        test_timeout_boundary(
            "TC_TIMEOUT_BEFORE_1MS",
            999990 ns,
            true,
            rst,
            dut_mosi,
            dut_miso
        );


        test_timeout_boundary(
            "TC_TIMEOUT_AFTER_1MS",
            1000010 ns,
            false,
            rst,
            dut_mosi,
            dut_miso
        );


        test_timeout_boundary(
            "TC_TIMEOUT_AFTER_1MS_100NS",
            1000100 ns,
            false,
            rst,
            dut_mosi,
            dut_miso
        );


        wait for 10*c_CLK_per;

        run_clk_gen <= '0';

        report "ALL TESTS FINISHED" severity note;

        wait;

    end process;

end Behavioral;