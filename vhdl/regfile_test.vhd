library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity rf is
  port (clk, we : in bit; waddr : in unsigned(1 downto 0); wdata : in unsigned(7 downto 0);
        raddr : in unsigned(1 downto 0); rdata : out unsigned(7 downto 0));
end entity;

architecture rtl of rf is
  type regs_t is array (0 to 3) of unsigned(7 downto 0);
  signal regs : regs_t;
begin
  process (clk) begin
    if rising_edge(clk) then
      if we = '1' then regs(to_integer(waddr)) <= wdata; end if;
    end if;
  end process;
  rdata <= regs(to_integer(raddr));
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity t is end entity;
architecture test of t is
  signal clk, we : bit := '0';
  signal waddr, raddr : unsigned(1 downto 0); signal wdata, rdata : unsigned(7 downto 0);
begin
  d : entity work.rf port map (clk, we, waddr, wdata, raddr, rdata);
  clk <= not clk after 5 ns;
  process begin
    we <= '1'; waddr <= "10"; wdata <= to_unsigned(99, 8); wait for 10 ns;
    we <= '0'; raddr <= "10"; wait for 10 ns;
    std.env.finish;
  end process;
end architecture;
