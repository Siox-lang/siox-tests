package alu_pkg is
  type aluop is (op_add, op_sub, op_sll, op_slt, op_sltu, op_xor, op_srl, op_sra, op_or, op_and);
end package;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.alu_pkg.all;
entity alu is
  port (a, b : in unsigned(31 downto 0); op : in aluop; y : out unsigned(31 downto 0); zero : out std_logic);
end entity;

architecture rtl of alu is
  signal sh, r : unsigned(31 downto 0);
begin
  sh <= b and to_unsigned(31, 32);
  select_result : process (all) begin
    r <= (others => '0');
    case op is
      when op_add => r <= a + b;
      when op_sub => r <= a - b;
      when op_sll => r <= shift_left(a, to_integer(sh));
      when op_slt => if signed(a) < signed(b) then r <= to_unsigned(1, 32); else r <= to_unsigned(0, 32); end if;
      when op_sltu => if a < b then r <= to_unsigned(1, 32); else r <= to_unsigned(0, 32); end if;
      when op_xor => r <= a xor b;
      when op_srl => r <= shift_right(a, to_integer(sh));
      when op_sra => r <= unsigned(shift_right(signed(a), to_integer(sh)));
      when op_or => r <= a or b;
      when op_and => r <= a and b;
    end case;
  end process;
  y <= r;
  zero <= '1' when r = 0 else '0';
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.alu_pkg.all;
entity alutest is end entity;
architecture test of alutest is
  signal a, b : unsigned(31 downto 0) := (others => '0'); signal op : aluop;
  signal y : unsigned(31 downto 0); signal zero : std_logic;
begin
  dut : entity work.alu port map (a, b, op, y, zero);
  process begin
    a <= to_unsigned(100, 32); b <= to_unsigned(30, 32); op <= op_add; wait for 1 ns;
    op <= op_sub; wait for 1 ns;
    a <= to_unsigned(5, 32); b <= to_unsigned(5, 32); op <= op_sub; wait for 1 ns;
    a <= to_unsigned(1, 32); b <= to_unsigned(4, 32); op <= op_sll; wait for 1 ns;
    a <= to_unsigned(240, 32); b <= to_unsigned(15, 32); op <= op_and; wait for 1 ns;
    a <= to_unsigned(240, 32); b <= to_unsigned(15, 32); op <= op_or; wait for 1 ns;
    a <= to_unsigned(255, 32); b <= to_unsigned(15, 32); op <= op_xor; wait for 1 ns;
    a <= to_unsigned(256, 32); b <= to_unsigned(4, 32); op <= op_srl; wait for 1 ns;
    a <= x"FFFFFFFF"; b <= to_unsigned(1, 32); op <= op_slt; wait for 1 ns;
    op <= op_sltu; wait for 1 ns;
    a <= x"FFFFFFF8"; b <= to_unsigned(1, 32); op <= op_sra; wait for 1 ns;
    std.env.finish;
  end process;
end architecture;
