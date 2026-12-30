library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity uart is
  port (clk, rst, send : in bit; datain : in unsigned(7 downto 0); tx : out std_logic; busy : out bit);
end entity;

architecture rtl of uart is
  type txstate is (idle, start, data, stop);
  signal state : txstate := idle;
  signal sh : unsigned(7 downto 0) := (others => '0');
  signal cnt : unsigned(3 downto 0) := (others => '0');
  signal txr : std_logic := '1';
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= idle; txr <= '1'; cnt <= (others => '0');
      else
        case state is
          when idle =>
            txr <= '1';
            if send = '1' then sh <= datain; state <= start; end if;
          when start => txr <= '0'; cnt <= (others => '0'); state <= data;
          when data =>
            txr <= sh(0);
            sh <= shift_right(sh, 1);
            if cnt = 7 then state <= stop; else cnt <= cnt + 1; end if;
          when stop => txr <= '1'; state <= idle;
        end case;
      end if;
    end if;
  end process;
  tx <= txr;
  busy <= '0' when state = idle else '1';
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity uartfsmtest is end entity;
architecture test of uartfsmtest is
  signal clk, rst, send, busy : bit := '0';
  signal d : unsigned(7 downto 0) := (others => '0'); signal tx : std_logic;
begin
  u : entity work.uart port map (clk, rst, send, d, tx, busy);
  clk <= not clk after 5 ns;
  process begin
    d <= to_unsigned(165, 8); send <= '1';
    wait until rising_edge(clk); wait for 1 ns;
    send <= '0';
    for i in 0 to 9 loop wait until rising_edge(clk); wait for 1 ns; end loop;
    std.env.finish;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity uartresettest is end entity;
architecture test of uartresettest is
  signal clk, rst, send, busy : bit := '0';
  signal d : unsigned(7 downto 0) := (others => '0'); signal tx : std_logic;
begin
  u : entity work.uart port map (clk, rst, send, d, tx, busy);
  clk <= not clk after 5 ns;
  process begin
    d <= to_unsigned(165, 8); send <= '1';
    wait until rising_edge(clk); wait for 1 ns;
    send <= '0';
    wait until rising_edge(clk); wait for 1 ns;
    rst <= '1';
    wait until rising_edge(clk); wait for 1 ns;
    wait until rising_edge(clk); wait for 1 ns;
    rst <= '0'; send <= '1';
    wait until rising_edge(clk); wait for 1 ns;
    send <= '0';
    wait until rising_edge(clk); wait for 1 ns;
    wait until rising_edge(clk); wait for 1 ns;
    std.env.finish;
  end process;
end architecture;
