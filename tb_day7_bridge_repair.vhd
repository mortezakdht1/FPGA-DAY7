library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_day7_bridge_repair is
end entity;

architecture sim of tb_day7_bridge_repair is
    signal clk     : std_logic := '0';
    signal reset_n : std_logic := '0';
    signal start   : std_logic := '0';
    signal done    : std_logic;
    signal sum_out : unsigned(63 downto 0);
begin

    clk <= not clk after 5 ns;

    dut: entity work.day7_bridge_repair
        port map(
            clk     => clk,
            reset_n => reset_n,
            start   => start,
            done    => done,
            sum_out => sum_out
        );

    process
    begin
        reset_n <= '0';
        wait for 30 ns;
        reset_n <= '1';
        wait for 30 ns;

        start <= '1';
        wait for 10 ns;
        start <= '0';

        wait until done = '1';
        wait for 20 ns;

        report "SUM = " & integer'image(to_integer(sum_out));

        assert to_integer(sum_out) = 3749
            report "Wrong result"
            severity failure;

        wait;
    end process;

end architecture;
