library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity lfsr is
  port (clk, rst, en : in bit; q : out unsigned(7 downto 0); tap : out std_logic);
end entity;

architecture rtl of lfsr is
  signal v : unsigned(7 downto 0) := to_unsigned(1, 8);
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then v <= to_unsigned(1, 8);
      elsif en = '1' then v <= shift_left(v, 1) or resize(v(7 downto 7) xor v(5 downto 5), 8);
      end if;
    end if;
  end process;
  q <= v;
  tap <= v(7) xor v(5);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity lfsrtest is end entity;
architecture test of lfsrtest is
  signal clk, en : bit := '0'; signal rst : bit := '1';
begin
  dut : entity work.lfsr port map (clk, rst, en, open, open);
  process begin
    wait for 1 ns;
    clk <= '1'; wait for 1 ns; clk <= '0'; wait for 1 ns;
    rst <= '0'; en <= '1';
    for i in 0 to 7 loop
      clk <= '1'; wait for 1 ns; clk <= '0'; wait for 1 ns;
    end loop;
    std.env.finish;
  end process;
end architecture;
