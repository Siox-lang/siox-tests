library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity fifo is
  port (clk, push, pop : in bit; din : in unsigned(7 downto 0);
        dout : out unsigned(7 downto 0); full, empty : out std_logic);
end entity;

architecture rtl of fifo is
  type mem_t is array (0 to 3) of unsigned(7 downto 0);
  signal mem : mem_t;
  signal head, tail : unsigned(1 downto 0) := (others => '0');
  signal count : unsigned(2 downto 0) := (others => '0');
begin
  process (clk) begin
    if rising_edge(clk) then
      if push = '1' then
        if count < 4 then
          mem(to_integer(tail)) <= din;
          tail <= tail + 1;
          if pop = '1' then
            if count = 0 then count <= count + 1; end if;
          else
            count <= count + 1;
          end if;
        end if;
      end if;
      if pop = '1' then
        if count > 0 then
          head <= head + 1;
          if push = '1' then
            if count = 4 then count <= count - 1; end if;
          else
            count <= count - 1;
          end if;
        end if;
      end if;
    end if;
  end process;
  dout  <= mem(to_integer(head));
  full  <= '1' when count = 4 else '0';
  empty <= '1' when count = 0 else '0';
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity fifotest is end entity;
architecture test of fifotest is
  signal clk, push, pop : bit := '0';
  signal din : unsigned(7 downto 0) := (others => '0');
  signal dout : unsigned(7 downto 0); signal full, empty : std_logic;
begin
  d : entity work.fifo port map (clk, push, pop, din, dout, full, empty);
  clk <= not clk after 5 ns;
  process begin
    wait for 1 ns;
    push <= '1'; din <= to_unsigned(11, 8); wait for 10 ns;
    din <= to_unsigned(22, 8); wait for 10 ns;
    din <= to_unsigned(33, 8); wait for 10 ns;
    push <= '0';
    pop <= '1'; wait for 10 ns; pop <= '0';
    pop <= '1'; wait for 10 ns; pop <= '0';
    pop <= '1'; wait for 10 ns; pop <= '0';
    wait for 0 ns;  -- a Siox test finishes the instant it ends in
    std.env.finish;
  end process;
end architecture;
