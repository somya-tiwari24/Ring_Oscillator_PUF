library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Ring_Oscillator is
	generic (RO_ChainLength: integer := 5
				);
	port(	ENABLE : in  std_logic;
			RO_OUT: out  std_logic
			);
end Ring_Oscillator;

architecture structure of Ring_Oscillator is
  signal RO_Path_Inv : std_logic_vector(RO_ChainLength-1 downto 0);
-- The following attributes stop delay/inverter logic chain from being optimised
-- Keeps the nodes being absorbed/collapsed and allows creating a combinational loop  
  ATTRIBUTE KEEP: BOOLEAN;
  ATTRIBUTE SYN_KEEP: BOOLEAN;
  ATTRIBUTE KEEP of RO_Path_Inv: signal is TRUE;
  ATTRIBUTE SYN_KEEP of RO_Path_Inv: signal is TRUE;
  
begin

--This line raises an error if the user specifies a RO with even number of inverting elements. Will not generate any hardware
assert RO_ChainLength mod 2 = 1 report "The number of inverting elements should be an odd number.. Change RO_ChainLength!" severity failure;

gen_ring_osc:
		for i in 2 to RO_ChainLength generate
				RO_Path_Inv(i-1) <= not RO_Path_Inv(i-2);
		end generate;
-- NAND GATES ACTS AS INVERTER WHEN '1'; So when ENABLE=1, you get oscillations else RO chain is broken and no oscillations are produced 		
RO_Path_Inv(0) <= RO_Path_Inv(RO_ChainLength-1) nand enable;  

RO_OUT <= RO_Path_Inv(RO_ChainLength-2);

end structure;