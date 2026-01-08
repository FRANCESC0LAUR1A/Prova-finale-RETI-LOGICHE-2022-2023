library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity project_reti_logiche is
port (
i_clk : in std_logic;
i_rst : in std_logic;
i_start : in std_logic;
i_w : in std_logic;
o_z0 : out std_logic_vector(7 downto 0);
o_z1 : out std_logic_vector(7 downto 0);
o_z2 : out std_logic_vector(7 downto 0);
o_z3 : out std_logic_vector(7 downto 0);
o_done : out std_logic;
o_mem_addr : out std_logic_vector(15 downto 0);
i_mem_data : in std_logic_vector(7 downto 0);
o_mem_we : out std_logic;
o_mem_en : out std_logic
);
end project_reti_logiche;

architecture arch of project_reti_logiche is

component datapathv1 is
port(
i_clk : in std_logic;
i_rst : in std_logic;
i_w : in std_logic;

async_count_rst: in std_logic;
count_rst: in std_logic;
kc: in std_logic;
addr_load: in std_logic;
c_load: in std_logic;
data_load: in std_logic;



o_z0 : out std_logic_vector(7 downto 0);
o_z1 : out std_logic_vector(7 downto 0);
o_z2 : out std_logic_vector(7 downto 0);
o_z3 : out std_logic_vector(7 downto 0);

clear_usc: in std_logic;
view_usc : in std_logic;

o_mem_addr : out std_logic_vector(15 downto 0);
i_mem_data : in std_logic_vector(7 downto 0)
);
end component;

signal async_count_rst: std_logic;
signal count_rst: std_logic;
signal kc : std_logic;
signal addr_load : std_logic;
signal data_load: std_logic;
signal clear_usc: std_logic;
signal view_usc : std_logic := '0';
signal c_load : std_logic;
type S is (S0,S1,S2,S3,S4,S5);
signal curr_state : S := S0;
signal  next_state : S;
begin


o_done<=view_usc;

DP0: datapathv1
port map(
i_clk,i_rst,i_w,async_count_rst,count_rst,kc,addr_load,c_load,data_load,o_z0,o_z1,o_z2,o_z3,
clear_usc,view_usc, o_mem_addr,i_mem_data

);



    process(i_rst,i_clk)
    begin
    if(i_rst='1') then
        curr_state<=S0;
        
    elsif(i_clk'event and i_clk='1') then
        curr_state<=next_state;
    end if;
        
    end process;
    
    
 process(curr_state,i_rst,i_start)
 begin
    
    
    next_state<= curr_state;
    
    
    --RESET ASINCRONO
    if(i_rst='1') then
            addr_load<= '0';
            c_load<= '0';
            kc<= '0';
            data_load<='0';
            view_usc<='0';
            clear_usc<='1';
            
            o_mem_en<='0';
            o_mem_we<='0';
            
            async_count_rst<='1';
            count_rst<= '1';
    
 
    
    
    else
     
   
           
           --impostazioni di default
           o_mem_en<='0';
           o_mem_we<='0';
               
           addr_load<='0';
           c_load<= '0';
           kc<= '0';
           count_rst<= '1'; 
           
           data_load<='0'; 
           view_usc<='0';
           clear_usc<='0';
           async_count_rst<='0';
            case curr_state is
            
            
            when S0 =>
                
                if i_start='1' then
                    kc<= '1'; 
                    count_rst<= '0';   
                      
                    next_state <= S1;
                    
                else
                    --next_state<=S0
                end if;
                        
                        
                when S1=>
                 if i_start='1' then
                       kc<= '1'; 
                       count_rst<= '0'; 
                       
                       
                                           
                else
                   addr_load<= '1';
                   c_load<= '1';
 
                   count_rst<= '1';
             
                   next_state<=S2;
                   
                   
                   
               end if;
                       
               when S2=>
               

                   
                   o_mem_en<='1';
                   
                   next_state<=S3;
                   
                   when S3 =>
                   o_mem_en<='0';
                   data_load<='1';
                   next_state<=S4;
                   
                   
                   when S4=>
                  
                   data_load<='0';
                   view_usc<='1';
                   next_state<=S5;
                   when S5=>
                   view_usc<='0';
              
                   
                   --metto tutto a 0
                   next_state<=S0;
                   
                                       
               end case;
       end if;
    
       
end process;
                
    
    
end arch;





library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity datapathv1 is
port(
i_clk : in std_logic;
i_rst : in std_logic;
i_w : in std_logic;

async_count_rst: in std_logic;
count_rst: in std_logic;

kc: in std_logic;
addr_load: in std_logic;
c_load: in std_logic;
data_load: in std_logic;

o_z0 : out std_logic_vector(7 downto 0);
o_z1 : out std_logic_vector(7 downto 0);
o_z2 : out std_logic_vector(7 downto 0);
o_z3 : out std_logic_vector(7 downto 0);

clear_usc: in std_logic;
view_usc : in std_logic;

o_mem_addr : out std_logic_vector(15 downto 0);
i_mem_data : in std_logic_vector(7 downto 0)

);
end datapathv1;

architecture arch of datapathv1 is

signal o_mux_addr : STD_LOGIC_VECTOR (17 downto 0);
signal o_count: STD_LOGIC_VECTOR (4 downto 0);
signal o_reg_addr: STD_LOGIC_VECTOR (17 downto 0);
signal o_reg_count: STD_LOGIC_VECTOR (4 downto 0);

signal o_saved_usc: STD_LOGIC_VECTOR(31 downto 0);
signal usc: STD_LOGIC_VECTOR(31 downto 0);

signal only_ch: std_logic_vector(1 downto 0);
signal only_addr: std_logic_vector(15 downto 0);




component inc5v1 is
port(CLK,RESET,ASYNC_RESET, EN : in std_logic;
Q : out std_logic_vector(4 downto 0));
end component;


begin
I0: inc5v1 port map(i_clk,count_rst,async_count_rst,kc,o_count);


only_ch(0)<= o_reg_addr(1);
only_ch(1)<= o_reg_addr(0);

only_addr<= o_reg_addr(17 downto 2);



with view_usc select
        usc <= "00000000000000000000000000000000" when '0',
                    o_saved_usc when '1',
                    "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" when others;

o_z0<=usc(7 downto 0);
o_z1<=usc(15 downto 8);
o_z2<=usc(23 downto 16);
o_z3<=usc(31 downto 24);


process(only_addr,o_reg_count)
variable c: std_logic_vector(4 downto 0);
variable counter: UNSIGNED(4 downto 0);
begin

c:="00000";
if(to_integer(UNSIGNED(o_reg_count))>=3) then
counter:=UNSIGNED(o_reg_count)-2;

    for i in 0 to 15 loop
            if(c=std_logic_vector(counter)) then
            else
                o_mem_addr(i)<= only_addr(to_integer(counter)-i-1);
                c:=std_logic_vector(unsigned(c)+1);
        end if;
    end loop;
end if; 

for j in 0 to 15 loop
        if(j>=to_integer(unsigned(c))) then
            o_mem_addr(j)<='0';
        end if;
        
end loop;




end process;





process(i_clk, i_rst)
begin
    if(i_rst = '1') then
        o_reg_addr <= "000000000000000000";
    elsif i_clk'event and i_clk = '1' then
        if(addr_load = '1') then
            o_reg_addr <= o_mux_addr;
        end if;
    end if;
end process;
    
process(i_clk, i_rst)
begin
        if(i_rst = '1') then
            o_reg_count <= "00000";
        elsif i_clk'event and i_clk = '1' then
            if(c_load = '1') then
                o_reg_count <= o_count;
            end if;
        end if;
    end process;
        
process(i_clk, clear_usc)
    begin
        if(clear_usc = '1') then
            o_saved_usc <= "00000000000000000000000000000000";
        elsif i_clk'event and i_clk = '1' then
            if(data_load = '1') then
                if(only_ch="00") then
                    o_saved_usc(7 downto 0)<= i_mem_data;
                elsif(only_ch="01") then
                    o_saved_usc(15 downto 8)<= i_mem_data;
                elsif(only_ch="10") then 
                    o_saved_usc(23 downto 16)<= i_mem_data;
              elsif(only_ch="11") then 
                    o_saved_usc(31 downto 24)<= i_mem_data;
              end if;
            end if;
        end if;
    end process;
            


process(i_clk, i_rst)
    begin
            if(i_rst = '1') then
                o_mux_addr <= "000000000000000000";
            elsif i_clk'event and i_clk = '1' then
                if(o_count = "00000") then
                    o_mux_addr(0)<= i_w;
                elsif(o_count = "00001") then
                    o_mux_addr(1)<= i_w;
                elsif(o_count = "00010") then
                    o_mux_addr(2)<= i_w;
                elsif(o_count = "00011") then
                    o_mux_addr(3)<= i_w;
                elsif(o_count = "00100") then
                    o_mux_addr(4)<= i_w;
                elsif(o_count = "00101") then
                    o_mux_addr(5)<= i_w;
                elsif(o_count = "00110") then
                    o_mux_addr(6)<= i_w;
                elsif(o_count = "00111") then
                    o_mux_addr(7)<= i_w;
                elsif(o_count = "01000") then
                    o_mux_addr(8)<= i_w;
                elsif(o_count = "01001") then
                    o_mux_addr(9)<= i_w;
                elsif(o_count = "01010") then
                    o_mux_addr(10)<= i_w;
                elsif(o_count = "01011") then
                    o_mux_addr(11)<= i_w;
                elsif(o_count = "01100") then
                    o_mux_addr(12)<= i_w;
                elsif(o_count = "01101") then
                    o_mux_addr(13)<= i_w;
                elsif(o_count = "01110") then
                    o_mux_addr(14)<= i_w;
                elsif(o_count = "01111") then
                    o_mux_addr(15)<= i_w;
                elsif(o_count = "10000") then
                    o_mux_addr(16)<= i_w;
                elsif(o_count = "10001") then
                    o_mux_addr(17)<= i_w; 
                end if;
           end if;
        end process;    



end arch;


library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity inc5v1 is
   port(CLK, RESET,ASYNC_RESET, EN : in std_logic;
       Q : out std_logic_vector(4 downto 0)
      );
end inc5v1;

architecture behavioral of inc5v1 is
signal count : std_logic_vector(4 downto 0);
begin
process (ASYNC_RESET,RESET,CLK)
begin

       if(ASYNC_RESET'event and ASYNC_RESET='1') then
       count<="00000";
       end if;
       
       
       if (CLK'event and CLK='1') then
       
       if(RESET='1') then
       
             count <= "00000";
          elsif (EN = '1') then
              count <= count + "00001";
              end if;
              
              
 end if;
end process;


Q <= count;
end behavioral;
