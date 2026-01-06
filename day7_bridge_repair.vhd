library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity day7_bridge_repair is
    port(
        clk      : in  std_logic;
        reset_n  : in  std_logic;
        start    : in  std_logic;
        done     : out std_logic;
        sum_out  : out unsigned(63 downto 0)
    );
end entity;

architecture rtl of day7_bridge_repair is

    constant NUM_EQ  : integer := 9;
    constant MAX_TERMS : integer := 4;

    type int_arr_t is array (0 to MAX_TERMS-1) of integer;
    type eq_arr_t  is array (0 to NUM_EQ-1) of int_arr_t;
    type len_arr_t is array (0 to NUM_EQ-1) of integer range 2 to MAX_TERMS;
    type tgt_arr_t is array (0 to NUM_EQ-1) of integer;

    constant EQ_LEN : len_arr_t := (2,3,2,2,4,3,3,4,4);

    constant TARGETS : tgt_arr_t := (
        190,
        3267,
        83,
        156,
        7290,
        161011,
        192,
        21037,
        292
    );

    constant TERMS : eq_arr_t := (
        (10, 19, 0, 0),
        (81, 40, 27, 0),
        (17, 5, 0, 0),
        (15, 6, 0, 0),
        (6, 8, 6, 15),
        (16, 10, 13, 0),
        (17, 8, 14, 0),
        (9, 7, 18, 13),
        (11, 6, 16, 20)
    );

    function eval_expr(nums : int_arr_t; L : integer; mask : integer) return integer is
        variable acc : integer;
    begin
        acc := nums(0);
        if L >= 2 then
            for i in 0 to L-2 loop
                if ((mask / (2**i)) mod 2) = 0 then
                    acc := acc + nums(i+1);
                else
                    acc := acc * nums(i+1);
                end if;
            end loop;
        end if;
        return acc;
    end function;

    function pow2(n : integer) return integer is
        variable p : integer := 1;
    begin
        for i in 1 to n loop
            p := p * 2;
        end loop;
        return p;
    end function;

    type state_t is (IDLE, INIT_EQ, TRY_MASK, NEXT_EQ, FINISH);
    signal state : state_t := IDLE;

    signal eq_idx    : integer range 0 to NUM_EQ := 0;
    signal mask_idx  : integer range 0 to 7 := 0;
    signal max_mask  : integer range 1 to 8 := 1;

    signal acc_sum   : unsigned(63 downto 0) := (others => '0');
    signal found_ok  : std_logic := '0';

begin

    process(clk, reset_n)
        variable L   : integer;
        variable v   : integer;
        variable tgt : integer;
    begin
        if reset_n = '0' then
            state    <= IDLE;
            eq_idx   <= 0;
            mask_idx <= 0;
            max_mask <= 1;
            acc_sum  <= (others => '0');
            found_ok <= '0';
            done     <= '0';

        elsif rising_edge(clk) then
            case state is

                when IDLE =>
                    done <= '0';
                    if start = '1' then
                        acc_sum <= (others => '0');
                        eq_idx  <= 0;
                        state   <= INIT_EQ;
                    end if;

                when INIT_EQ =>
                    L := EQ_LEN(eq_idx);
                    max_mask <= pow2(L-1);
                    mask_idx <= 0;
                    found_ok <= '0';
                    state    <= TRY_MASK;

                when TRY_MASK =>
                    L   := EQ_LEN(eq_idx);
                    tgt := TARGETS(eq_idx);
                    v   := eval_expr(TERMS(eq_idx), L, mask_idx);

                    if v = tgt then
                        found_ok <= '1';
                    end if;

                    if mask_idx = max_mask-1 then
                        state <= NEXT_EQ;
                    else
                        mask_idx <= mask_idx + 1;
                    end if;

                when NEXT_EQ =>
                    if found_ok = '1' then
                        acc_sum <= acc_sum + to_unsigned(TARGETS(eq_idx), 64);
                    end if;

                    if eq_idx = NUM_EQ-1 then
                        state <= FINISH;
                    else
                        eq_idx <= eq_idx + 1;
                        state  <= INIT_EQ;
                    end if;

                when FINISH =>
                    done <= '1';
                    state <= FINISH;

            end case;
        end if;
    end process;

    sum_out <= acc_sum;

end architecture;
