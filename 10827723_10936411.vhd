-- Developer personal codes: 10827723_10936411
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity project_reti_logiche is
    Port (
            i_clk : in  STD_LOGIC;
            i_rst : in  STD_LOGIC;
            i_start : in STD_LOGIC;
            i_add : in STD_LOGIC_VECTOR(15 downto 0);
            
            o_done : out STD_LOGIC := '0';
            
            o_mem_addr : out STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
            i_mem_data : in std_logic_vector(7 downto 0) := (others => '0');
            o_mem_data : out std_logic_vector(7 downto 0) := (others => '0');
            o_mem_we : out std_logic := '0';
            o_mem_en : out std_logic := '0'
        );
end project_reti_logiche;

architecture Behavioral of project_reti_logiche is
    --main fsa states
    type state_type_main is (TOSTART, S0, S1, S2, S3, S4, S5, S6, S7, S8, S9, S10, S11, S12, S13, S14,
         S15, S16, S17, S18, S19, S20);

    --demux1 signals
    signal demux1_out0, demux1_out1, demux1_out2, demux1_out3 : std_logic_vector(7 downto 0);
    --demux2 signals
    signal demux2_out0, demux2_out1 : std_logic_vector(7 downto 0);
    
    --main fsa signals
    signal main_fsa_current_state : state_type_main := TOSTART;
    signal main_fsa_next_state : state_type_main := TOSTART;
    signal main_Y : unsigned(3 downto 0) := "0000";
    
    --K length signal
    signal K_length : std_logic_vector(15 downto 0) := (others => '0');
    
    --S byte signal
    signal S_byte : unsigned(7 downto 0) := (others => '0');
    
    --C coefficients
        signal C_1 : signed(7 downto 0) := (others => '0');  
        signal C_2 : signed(7 downto 0) := (others => '0');
        signal C_3 : signed(7 downto 0) := (others => '0');
        signal C_4 : signed(7 downto 0) := (others => '0');
        signal C_5 : signed(7 downto 0) := (others => '0');
        signal C_6 : signed(7 downto 0) := (others => '0');
        signal C_7 : signed(7 downto 0) := (others => '0');
        signal C_8 : signed(7 downto 0) := (others => '0');  
        signal C_9 : signed(7 downto 0) := (others => '0');
        signal C_10 : signed(7 downto 0) := (others => '0');
        signal C_11 : signed(7 downto 0) := (others => '0');
        signal C_12 : signed(7 downto 0) := (others => '0');
        signal C_13 : signed(7 downto 0) := (others => '0');
        signal C_14 : signed(7 downto 0) := (others => '0');    
        
        --W shift register for order 3 filter
        signal F3_W_i_plus_2 : signed(7 downto 0) := (others => '0');
        signal F3_W_i_plus_1 : signed(7 downto 0) := (others => '0');
        signal F3_W_i_zero : signed(7 downto 0) := (others => '0');
        signal F3_W_i_minus_1 : signed(7 downto 0) := (others => '0');
        signal F3_W_i_minus_2 : signed(7 downto 0) := (others => '0');
        
        --W shift register for order 5 filter
        signal F5_W_i_plus_3 : signed(7 downto 0) := (others => '0');
        signal F5_W_i_plus_2 : signed(7 downto 0) := (others => '0');
        signal F5_W_i_plus_1 : signed(7 downto 0) := (others => '0');
        signal F5_W_i_zero : signed(7 downto 0) := (others => '0');
        signal F5_W_i_minus_1 : signed(7 downto 0) := (others => '0');
        signal F5_W_i_minus_2 : signed(7 downto 0) := (others => '0');
        signal F5_W_i_minus_3 : signed(7 downto 0) := (others => '0');
    
        --W products for order 3 filter
        signal F3_P2 : signed(15 downto 0) := (others => '0');
        signal F3_P3 : signed(15 downto 0) := (others => '0');
        signal F3_P4 : signed(15 downto 0) := (others => '0');
        signal F3_P5 : signed(15 downto 0) := (others => '0');
        signal F3_P6 : signed(15 downto 0) := (others => '0');
       
        --W products for order 5 filter
        signal F5_P1 : signed(15 downto 0) := (others => '0');
        signal F5_P2 : signed(15 downto 0) := (others => '0');
        signal F5_P3 : signed(15 downto 0) := (others => '0');
        signal F5_P4 : signed(15 downto 0) := (others => '0');
        signal F5_P5 : signed(15 downto 0) := (others => '0');
        signal F5_P6 : signed(15 downto 0) := (others => '0');
        signal F5_P7 : signed(15 downto 0) := (others => '0');
        
            --The following signals are used for the order-3 tree of sums and normalization
        
        --Signals of the tree of sums
        --Lower level (one)
        signal F3_SUM_S1_A : signed(16 downto 0) := (others => '0'); -- F3_P2 + F3_P3
        signal F3_SUM_S1_B : signed(16 downto 0) := (others => '0'); -- F3_P4 + F3_P5
        signal F3_SUM_S1_C : signed(16 downto 0) := (others => '0'); -- F3_P6 (pass-through)
        
        --Middle level (two)
        signal F3_SUM_S2_A : signed(17 downto 0) := (others => '0'); -- S1_A + S1_B
        signal F3_SUM_S2_B : signed(17 downto 0) := (others => '0'); -- S1_C (pass-through)
        
        --High level (three) containing the result
        signal F3_FINAL_SUM : signed(18 downto 0) := (others => '0');
            
        --Signals of the normalization step for order 3 filter
        signal F3_NORM_A : signed(18 downto 0) := (others => '0');
        signal F3_NORM_B : signed(18 downto 0) := (others => '0');
        signal F3_NORM_C : signed(18 downto 0) := (others => '0');
        signal F3_NORM_D : signed(18 downto 0) := (others => '0');
        
       --Normalization intermediate sums for order 3 filter
        signal F3_SUM_S4_A : signed(19 downto 0) := (others => '0');
        signal F3_SUM_S4_B : signed(19 downto 0) := (others => '0');
        
        --Normalization final sum for order 3 filter
        signal F3_final_value : signed(7 downto 0) := (others => '0');
        
        --Sign bit of the F3_SUM
        signal F3_SUM_MSB_1 : STD_LOGIC := '0'; --Of the just calculated sum
        signal F3_SUM_MSB_2 : STD_LOGIC := '0'; --Value to use
        
        --The following signals are used for the order-5 treeo f sums and normalization
        
        --Lower level of the sum tree
        signal F5_SUM_S1_A : signed(16 downto 0) := (others => '0'); --F5_P1 + F5_P2
        signal F5_SUM_S1_B : signed(16 downto 0) := (others => '0'); --F5_P4 + F5_P4
        signal F5_SUM_S1_C : signed(16 downto 0) := (others => '0'); --F5_P5 + F5_P6
        signal F5_SUM_S1_D : signed(16 downto 0) := (others => '0'); --F5_P7 pass through
        
        --Middle level of the sum tree
        signal F5_SUM_S2_A : signed(17 downto 0) := (others => '0');
        signal F5_SUM_S2_B : signed(17 downto 0) := (others => '0');
        
        --Upper level of the sum tree
        signal F5_FINAL_SUM : signed(18 downto 0) := (others => '0');
        
        --Normalization signals for order 5
        signal F5_NORM_A : signed(18 downto 0) := (others => '0');
        signal F5_NORM_B : signed(18 downto 0) := (others => '0');
        
        --Signals for the most significant bit
        signal F5_SUM_MSB_1 : STD_LOGIC := '0';
        
        --Signal for the filtered value to store
        signal F5_final_value : signed(7 downto 0) := (others => '0');
        
        --Signals for the output ports
        signal done_signal : STD_LOGIC := '0';
        
        --Signal to check if the computation can start
        signal startable : std_logic := '0';
        signal startable_2 : std_logic := '0';
        signal count_tmp : unsigned(2 downto 0) := (others => '0');
        
        --Signal to store and update i_add
            signal i_add_signal : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
            signal to_use_addr : unsigned(15 downto 0) := (others => '0');
            signal to_read_addr : unsigned(15 downto 0) := (others => '0');
            signal to_write_addr : unsigned(15 downto 0) := (others => '0');
            signal count : unsigned(15 downto 0) := (others => '0');
            signal written_count : unsigned(15 downto 0) := (others => '0');

            --Signal to pilot the o_mem_en port
            signal mem_en_signal : std_logic := '0';
            
            --Signal to pilot the o_mem_we port
            signal mem_we_signal : std_logic := '0';
            signal mem_we_delayer : std_logic := '0';
            
            --New ff linked at the top of the normalization trees
            signal mem1_to_store : std_logic_vector(7 downto 0) := (others => '0');
            signal mem2_to_store : std_logic_vector(7 downto 0) := (others => '0');
        
            --Out data signal
            signal mem_data_signal : std_logic_vector(7 downto 0) := (others => '0');
        
        begin
        
            --MAIN_FSA MODULE
            --i_clk process for main_fsa
            process(i_clk, i_rst)
            begin
                if i_rst = '1' or i_start = '0' then
                    main_fsa_current_state <= TOSTART;
                elsif (rising_edge(i_clk) and startable_2 = '1') then
                    main_fsa_current_state <= main_fsa_next_state;
                end if;
            end process;
        
        --Main FSA
        process(main_fsa_current_state)
        begin
                main_fsa_next_state <= main_fsa_current_state;
                main_Y <= "0000";
                
                case main_fsa_current_state is
                    when TOSTART => main_fsa_next_state <= S0; main_Y <= "1111";
                    when S0 => main_fsa_next_state <= S1;  main_Y <= "0000";
                    when S1 => main_fsa_next_state <= S2;  main_Y <= "0000";
                    when S2 => main_fsa_next_state <= S3;  main_Y <= "0001";
                    when S3 => main_fsa_next_state <= S4;  main_Y <= "0010";
                    when S4 => main_fsa_next_state <= S5;  main_Y <= "0010";
                    when S5 => main_fsa_next_state <= S6;  main_Y <= "0010";
                    when S6 => main_fsa_next_state <= S7;  main_Y <= "0010";
                    when S7 => main_fsa_next_state <= S8;  main_Y <= "0010";
                    when S8 => main_fsa_next_state <= S9;  main_Y <= "0010";
                    when S9 => main_fsa_next_state <= S10; main_Y <= "0010";
                    when S10 => main_fsa_next_state <= S11; main_Y <= "0010";
                    when S11 => main_fsa_next_state <= S12; main_Y <= "0010";
                    when S12 => main_fsa_next_state <= S13; main_Y <= "0010";
                    when S13 => main_fsa_next_state <= S14; main_Y <= "0010";
                    when S14 => main_fsa_next_state <= S15; main_Y <= "0010";
                    when S15 => main_fsa_next_state <= S16; main_Y <= "0010";
                    when S16 => main_fsa_next_state <= S17; main_Y <= "0010";
                    when S17 => main_fsa_next_state <= S18; main_Y <= "0111";
                    when S18 => main_fsa_next_state <= S19; main_Y <= "1000";
                    when S19 => main_fsa_next_state <= S20; main_Y <= "1001";
                    when S20 => main_fsa_next_state <= S18; main_Y <= "1010";
                    when others => main_fsa_next_state <= TOSTART; main_Y <= "0000";
                end case;
        end process;
        
        --FIRST DEMUX MODULE
            --First demux
            with main_Y select
                demux1_out0 <= i_mem_data when "0000",
                             (others => '0') when others;
        
            with main_Y select
                demux1_out1 <= i_mem_data when "0001",
                             (others => '0') when others;
        
            with main_Y select
                demux1_out2 <= i_mem_data when "0010",
                             (others => '0') when others;
        
            with main_Y select
                demux1_out3 <= i_mem_data when others;


         --Second demux
         process(i_clk, i_rst)
         begin
             if (i_rst = '1' or i_start = '0') then
                 demux2_out0 <= (others => '0');
                 demux2_out1 <= (others => '0');            
             elsif rising_edge(i_clk) then
                 if (main_fsa_current_state = S0 or main_fsa_current_state = S1) then
                     if main_fsa_current_state = S0 then
                         demux2_out0 <= i_mem_data;
                     end if;
                     if main_fsa_current_state = S1 then
                         demux2_out1 <= i_mem_data;
                     end if;
                 end if;
            end if;
         end process;
         
         
            --K LENGTH MODULE
             --i_clk process for K_lenght
             process(i_clk, i_rst)
                 begin
                     if (i_rst = '1' or i_start = '0') then
                         K_length <= (others => '0');
                     elsif rising_edge(i_clk) then
                        if main_fsa_current_state = S3 then
                            K_length <= demux2_out0 & demux2_out1;
                     end if;
                 end if;
             end process;
             
             --S BYTE MODULE
             process(i_clk, i_rst)
                begin
                    if (i_rst = '1' or i_start = '0') then
                        S_byte <= (others => '0');
                    elsif rising_edge(i_clk) then
                        if main_fsa_current_state = S2 then
                            S_byte <= unsigned(demux1_out1);
                    end if;    
                end if;
              end process;
          
          
            --C COEFFICIENTS MODULE
               --C coefficients synchronization
               process(i_clk, i_rst)
               begin
                  if (i_rst = '1' or i_start = '0') then
                      C_1 <= (others => '0');
                      C_2 <= (others => '0');
                      C_3 <= (others => '0');
                      C_4 <= (others => '0');
                      C_5 <= (others => '0');
                      C_6 <= (others => '0');
                      C_7 <= (others => '0');
                      C_8 <= (others => '0');
                      C_9 <= (others => '0');
                      C_10 <= (others => '0');
                      C_11 <= (others => '0');
                      C_12 <= (others => '0');
                      C_13 <= (others => '0');
                      C_14 <= (others => '0');
                  elsif rising_edge(i_clk) then
                      case main_fsa_current_state is
                          when S3 => C_1 <= signed(demux1_out2);
                          when S4 => C_2 <= signed(demux1_out2);
                          when S5 => C_3 <= signed(demux1_out2);
                          when S6 => C_4 <= signed(demux1_out2);
                          when S7 => C_5 <= signed(demux1_out2);
                          when S8 => C_6 <= signed(demux1_out2);
                          when S9 => C_7 <= signed(demux1_out2);
                          when S10 => C_8 <= signed(demux1_out2);
                          when S11 => C_9 <= signed(demux1_out2);
                          when S12 => C_10 <= signed(demux1_out2);
                          when S13 => C_11 <= signed(demux1_out2);
                          when S14 => C_12 <= signed(demux1_out2);
                          when S15 => C_13 <= signed(demux1_out2);
                          when S16 => C_14 <= signed(demux1_out2);
                          when others => null;
                      end case;
                  end if;
               end process;
 
 
    --W shift register order 3 synchronization and commutation
     process(i_clk, i_rst)
     begin
        if (i_rst = '1') then
            F3_W_i_plus_2 <= (others => '0');
            F3_W_i_plus_1 <= (others => '0');
            F3_W_i_zero <= (others => '0');
            F3_W_i_minus_1 <= (others => '0');
            F3_W_i_minus_2 <= (others => '0');
        elsif rising_edge(i_clk) then
            if(i_start = '0') then
                F3_W_i_plus_2 <= (others => '0');
                F3_W_i_plus_1 <= (others => '0');
                F3_W_i_zero <= (others => '0');
                F3_W_i_minus_1 <= (others => '0');
                F3_W_i_minus_2 <= (others => '0');          
            elsif ((main_fsa_current_state >= S17
                    --and main_fsa_current_state /= S17
                    and main_fsa_current_state /= S18
                    and main_fsa_current_state /= S20)
                 and S_byte(0) = '0') then
                    F3_W_i_minus_2 <= F3_W_i_minus_1;
                    F3_W_i_minus_1 <= F3_W_i_zero;
                    F3_W_i_zero <= F3_W_i_plus_1;
                    F3_W_i_plus_1 <= F3_W_i_plus_2;
                    if((count + unsigned(i_add)) >= (unsigned(k_length) + unsigned(i_add) + 17 + 1)) then
                        F3_W_i_plus_2 <= (others => '0');
                    else
                        F3_W_i_plus_2 <= signed(demux1_out3);
                    end if;
            end if;
        end if;
     end process;
     
     
     --W shift register order 5 synchronization and commutation
     process(i_clk, i_rst)
     begin
        if (i_rst = '1' or i_start = '0') then
             F5_W_i_plus_3 <= (others => '0');
             F5_W_i_plus_2 <= (others => '0');
             F5_W_i_plus_1 <= (others => '0');
             F5_W_i_zero <= (others => '0');
             F5_W_i_minus_1 <= (others => '0');
             F5_W_i_minus_2 <= (others => '0');
             F5_W_i_minus_3 <= (others => '0');
         elsif rising_edge(i_clk) then
             if ((main_fsa_current_state > S16
                  and main_fsa_current_state /= S18
                  and main_fsa_current_state /= S20)
                  and S_byte(0) = '1') then
                 F5_W_i_minus_3 <= F5_W_i_minus_2;
                 F5_W_i_minus_2 <= F5_W_i_minus_1;
                 F5_W_i_minus_1 <= F5_W_i_zero;
                 F5_W_i_zero <= F5_W_i_plus_1;
                 F5_W_i_plus_1 <= F5_W_i_plus_2;
                 F5_W_i_plus_2 <= F5_W_i_plus_3;
                 if((count + unsigned(i_add)) >= (unsigned(k_length) + unsigned(i_add) + 17 + 1)) then
                    F5_W_i_plus_3 <= (others => '0');
                 else
                    F5_W_i_plus_3 <= signed(demux1_out3);
                 end if;
             end if;
         end if;     
     end process;
     
         --W products order 3 filter
      process(i_clk, i_rst)
      begin
         if (i_rst = '1' or i_start = '0') then
             F3_P2 <= (others => '0');
             F3_P3 <= (others => '0');
             F3_P4 <= (others => '0');
             F3_P5 <= (others => '0');
             F3_P6 <= (others => '0');
         elsif (rising_edge(i_clk) and (main_fsa_current_state >= S17) 
                and S_byte(0) = '0') then
             F3_P2 <= (F3_W_i_minus_2 * C_2);
             F3_P3 <= (F3_W_i_minus_1 * C_3);
             F3_P4 <= (F3_W_i_zero * C_4);
             F3_P5 <= (F3_W_i_plus_1 * C_5);
             F3_P6 <= (F3_W_i_plus_2 * C_6);
         end if;
      end process;
      
      
      
      --W products order 5 filter
      process(i_clk, i_rst)
      begin
         if (i_rst = '1' or i_start = '0') then
             F5_P1 <= (others => '0');
             F5_P2 <= (others => '0');
             F5_P3 <= (others => '0');
             F5_P4 <= (others => '0');
             F5_P5 <= (others => '0');
             F5_P6 <= (others => '0');
             F5_P7 <= (others => '0');
         elsif (rising_edge(i_clk) and (main_fsa_current_state >= S17) and S_byte(0) = '1') then
             F5_P7 <= (F5_W_i_minus_3 * C_8);
             F5_P6 <= (F5_W_i_minus_2 * C_9);
             F5_P5 <= (F5_W_i_minus_1 * C_10);
             F5_P4 <= (F5_W_i_zero * C_11);
             F5_P3 <= (F5_W_i_plus_1 * C_12);
             F5_P2 <= (F5_W_i_plus_2 * C_13);
             F5_P1 <= (F5_W_i_plus_3 * C_14);
         end if;
      end process;     
      
      --Sums for order 3 filter
      process(i_clk, i_rst)
      begin
          if (i_rst = '1' or i_start = '0') then
              F3_SUM_S1_A <= (others => '0');
              F3_SUM_S1_B <= (others => '0');
              F3_SUM_S1_C <= (others => '0');
              F3_SUM_S2_A <= (others => '0');
              F3_SUM_S2_B <= (others => '0');
              F3_FINAL_SUM <= (others => '0');
          elsif rising_edge(i_clk) then
              if (S_byte(0) = '0') then
                      --This part of code is redundant, but allows to distinguish between states                       
                      if(main_fsa_current_state >= S17) then
                         --Third level
                          F3_FINAL_SUM <= resize(F3_SUM_S2_A, 19) + resize(F3_SUM_S2_B, 19);
                         --Second level
                          F3_SUM_S2_A <= resize(F3_SUM_S1_A, 18) + resize(F3_SUM_S1_B, 18);
                          F3_SUM_S2_B <= resize(F3_SUM_S1_C, 18);
                         --First level
                          F3_SUM_S1_A <= resize(F3_P2, 17) + resize(F3_P3, 17);
                          F3_SUM_S1_B <= resize(F3_P4, 17) + resize(F3_P5, 17);
                          F3_SUM_S1_C <= resize(F3_P6, 17);
                      --In the previous states, nothing happens                         
                  end if;
              end if;
          end if;
      end process;
      
      
      --Normalization stage 1: calculus of normalization addends for filter of order 3
      process(i_clk, i_rst)
      variable norm_a_tmp, norm_b_tmp, norm_c_tmp, norm_d_tmp : signed(18 downto 0) := (others => '0');
      begin
         if (i_rst = '1' or i_start = '0') then
            F3_NORM_A <= (others => '0');
            F3_NORM_B <= (others => '0');
            F3_NORM_C <= (others => '0');
            F3_NORM_D <= (others => '0');
         elsif rising_edge(i_clk) then
             if (main_fsa_current_state >= S17) then
                if(F3_final_sum >= 0) then
                     F3_NORM_A <= shift_right(F3_FINAL_SUM, 4);
                     F3_NORM_B <= shift_right(F3_FINAL_SUM, 6);
                     F3_NORM_C <= shift_right(F3_FINAL_SUM, 8);
                     F3_NORM_D <= shift_right(F3_FINAL_SUM, 10);
                else
                   norm_a_tmp := shift_right(F3_FINAL_SUM, 4);
                   norm_b_tmp := shift_right(F3_FINAL_SUM, 6);
                   norm_c_tmp := shift_right(F3_FINAL_SUM, 8);
                   norm_d_tmp := shift_right(F3_FINAL_SUM, 10);
                   F3_norm_a <= norm_a_tmp + 1;
                   F3_norm_b <= norm_b_tmp + 1;
                   F3_norm_c <= norm_c_tmp + 1;
                   F3_norm_d <= norm_d_tmp;
                end if;
              end if;
         end if;
      end process;
      
      
      --Normalization stage 2: intermediate sums filter of order 3
      process(i_clk, i_rst)
      begin
         if (i_rst = '1' or i_start = '0') then
             F3_SUM_S4_A <= (others => '0');
             F3_SUM_S4_B <= (others => '0');
         elsif rising_edge(i_clk) then
             F3_SUM_S4_A <= resize(F3_NORM_A, 20) + resize(F3_NORM_B, 20);
             F3_SUM_S4_B <= resize(F3_NORM_C, 20) + resize(F3_NORM_D, 20);
         end if;
      end process;
     
          --Synchronization and shifting of the F3_SUM_MSB values
      process(i_clk, i_rst)
      begin
         if (i_rst = '1' or i_start = '0') then
             F3_SUM_MSB_1 <= ('0');
             F3_SUM_MSB_2 <= ('0');
         elsif rising_edge(i_clk) then
             if (main_fsa_current_state >= S17) then
                 F3_SUM_MSB_2 <= F3_SUM_MSB_1;
                 F3_SUM_MSB_1 <= F3_FINAL_SUM(18);
             end if;
         end if;
      end process;
     
      --Normalization stage 3: sum of normalization addends filter of order 3
      process(i_clk, i_rst)
         variable sum_tmp : signed(20 downto 0);
         variable F3_SUM_MSB_2_ext : signed(20 downto 0) := (others => '0');
      begin
         if (i_rst = '1' or i_start = '0') then
             F3_final_value <= (others => '0');
         elsif rising_edge(i_clk) and main_fsa_current_state >= S17 then
             F3_SUM_MSB_2_ext(0) := F3_SUM_MSB_2;
             sum_tmp := resize(F3_SUM_S4_A, 21) + resize(F3_SUM_S4_B, 21) + F3_SUM_MSB_2_ext;
             if (sum_tmp > to_signed(127, 8)) then
                 F3_final_value <= to_signed(127, 8);
             elsif (sum_tmp < to_signed(-128, 8)) then
                 F3_final_value <= to_signed(-128, 8);
             else
             F3_final_value <= sum_tmp(7 downto 0);
             end if;
         end if;
      end process;
      
           
           --Sums for order 5 filter
           process(i_clk, i_rst)
           begin
               if (i_rst = '1' or i_start = '0') then
                   F5_SUM_S1_A <= (others => '0');
                   F5_SUM_S1_B <= (others => '0');
                   F5_SUM_S1_C <= (others => '0');
                   F5_SUM_S1_D <= (others => '0');                  
                   F5_SUM_S2_A <= (others => '0');
                   F5_SUM_S2_B <= (others => '0');
                   F5_FINAL_SUM <= (others => '0');
               elsif rising_edge(i_clk) then
                   if (S_byte(0) = '1') then
                          if(main_fsa_current_state >= S17) then
                              --Third level
                               F5_FINAL_SUM <= resize(F5_SUM_S2_A, 19) + resize(F5_SUM_S2_B, 19);
                              --Second level
                              F5_SUM_S2_A <= resize(F5_SUM_S1_A, 18) + resize(F5_SUM_S1_B, 18);
                              F5_SUM_S2_B <= resize(F5_SUM_S1_C, 18) + resize(F5_SUM_S1_D, 18);
                              --First level
                              F5_SUM_S1_A <= resize(F5_P1, 17) + resize(F5_P2, 17);
                              F5_SUM_S1_B <= resize(F5_P3, 17) + resize(F5_P4, 17);
                              F5_SUM_S1_C <= resize(F5_P5, 17) + resize(F5_P6, 17);
                              F5_SUM_S1_D <= resize(F5_P7, 17);                                                  
                           end if;
                   end if;
               end if;
           end process;
                
         --Normalization stage 1: calculus of normalization addends 
              process(i_clk, i_rst)
               variable norm_a_tmp, norm_b_tmp : signed(18 downto 0) := (others => '0');         
               begin
                  if (i_rst = '1' or i_start = '0') then
                     F5_NORM_A <= (others => '0');
                     F5_NORM_B <= (others => '0');
                  elsif rising_edge(i_clk) then
                      if (main_fsa_current_state >= S17) then
                          if(F5_final_sum >= 0) then
                              F5_NORM_A <= shift_right(F5_FINAL_SUM, 6);
                              F5_NORM_B <= shift_right(F5_FINAL_SUM, 10);
                          else
                             norm_a_tmp := shift_right(F5_FINAL_SUM, 6);
                             norm_b_tmp := shift_right(F5_FINAL_SUM, 10);
                             F5_norm_a <= norm_a_tmp + 1;
                             F5_norm_b <= norm_b_tmp + 1;
                          end if;
                      end if;
                  end if;
               end process;
               
               
              
               --Synchronization and shifting of the F5_SUM_MSB values
               process(i_clk, i_rst)
               begin
                  if (i_rst = '1' or i_start = '0') then
                      F5_SUM_MSB_1 <= ('0');
                  elsif rising_edge(i_clk) then
                      if (main_fsa_current_state >= S17) then
                          F5_SUM_MSB_1 <= F5_FINAL_SUM(18);
                      end if;
                  end if;
               end process;
              
               --Normalization final stage: sum of normalization addends
               process(i_clk, i_rst)
                  variable sum_tmp : signed(20 downto 0);
                  variable F5_SUM_MSB_1_ext : signed(20 downto 0) := (others => '0');
               begin
                  if (i_rst = '1' or i_start = '0') then
                      F5_final_value <= (others => '0');
                  elsif rising_edge(i_clk) and main_fsa_current_state >= S17 then
                      F5_SUM_MSB_1_ext(0) := F3_SUM_MSB_1;
                      sum_tmp := resize(F5_NORM_A, 21) + resize(F5_NORM_B, 21) + F5_SUM_MSB_1_ext;
                      if (sum_tmp > to_signed(127, 8)) then
                          F5_final_value <= to_signed(127, 8);
                      elsif (sum_tmp < to_signed(-128, 8)) then
                          F5_final_value <= to_signed(-128, 8);
                      else
                      F5_final_value <= sum_tmp(7 downto 0);
                      end if;
                  end if;
               end process;      
 
         -- Address signals synchronization process
               process(i_clk, i_rst)
               begin
                   if i_rst = '1' then
                       i_add_signal <= (others => '0');
                       to_use_addr <= (others => '0');
                       to_read_addr <= (others => '0');
                       to_write_addr <= (others => '0');
                       count <= "0000000000000000";
                       written_count <= (others => '0');
                   elsif rising_edge(i_clk) then
                       if i_start = '0' then
                           i_add_signal <= (others => '0');
                           to_use_addr <= (others => '0');
                           to_read_addr <= (others => '0');
                           to_write_addr <= (others => '0');
                           count <= "0000000000000000";
                           written_count <= (others => '0');
                       elsif startable = '0' then
                           i_add_signal <= i_add;
                       else
                           --Address for reading process
                           if(mem_en_signal = '1'  and (main_fsa_current_state /= S17 and
                               main_fsa_current_state /= S18 and main_fsa_current_state /= S20)) then
                                   to_use_addr <= count + unsigned(i_add);
                                   count <= count + 1;
                           --Address for writing process
                           elsif(mem_en_signal = '1' and main_fsa_current_state = S18) then
                                    to_use_addr <= written_count + unsigned(k_length) + unsigned(i_add) + 17;
                           end if;
                           --Written count increment
                           if(mem_we_signal = '1' and mem_en_signal = '1') then
                                written_count <= written_count + 1;
                           end if;
                       end if;
                   end if;
               end process;

                 --o_mem_en synchronization and commutation process
                process(i_clk, i_rst)
                begin
                    if(i_rst = '1') then
                        mem_en_signal <= '0';
                    elsif(rising_edge(i_clk) and i_start = '1') then
                        mem_en_signal <= '1';
                    end if;
                end process;
                
                
                 --Startable signal commutation and synchronization    
                 process(i_clk, i_rst)
                     begin
                         if i_rst = '1' or i_start = '0' then
                             startable <= '0';
                             count_tmp <= (others => '0');
                         elsif rising_edge(i_clk) then
                             if done_signal = '1' then
                                 startable <= '0';
                                 count_tmp <= (others => '0');
                             elsif i_start = '1' then
                                 if count_tmp /= "011" then
                                     count_tmp <= count_tmp + 1;
                                     startable <= '0';
                                 else
                                     startable <= '1';
                             end if;
                         end if;
                     end if;
                 end process;

               --Process to align startable with startable_2
                process(i_clk, i_rst)
                begin
                    if(i_rst = '1' or i_start = '0') then
                        startable_2 <= '0';
                    elsif(rising_edge(i_clk) and startable = '1') then
                        startable_2 <= '1';
                    end if;
                end process;
                
                --mem we signal synchronization and commutation
                process(i_clk, i_rst)
                begin
                      if(i_rst = '1' or i_start = '0') then
                          mem_we_signal <= '0';
                          mem_we_delayer <= '0';
                      elsif(rising_edge(i_clk) and main_fsa_current_state >= S17 and written_count < unsigned(K_length)) then
                         if(main_fsa_current_state = S18 and (count > 23)) then
                            if(S_byte(0) = '0') then
                                mem_we_signal <= '1';
                            else
                                if(mem_we_delayer = '0') then
                                    mem_we_delayer <= '1';
                                else
                                    mem_we_signal <= '1';
                                end if;
                            end if;
                         else
                             mem_we_signal <= '0';
                         end if;
                      end if;
                end process;

                
                --Preparing final data to be saved
                process(i_clk, i_rst)
                variable final_value : std_logic_vector(7 downto 0) := (others => '0');
                begin
                    if (i_rst = '1' or i_start = '0') then
                        mem1_to_store <= (others => '0');
                        mem2_to_store <= (others => '0');
                        mem_data_signal <= (others => '0');
                    elsif(rising_edge(i_clk)) then
                        if(S_byte(0) = '0') then
                            final_value := std_logic_vector(f3_final_value);
                        else
                            final_value := std_logic_vector(f5_final_value);
                        end if;
                        if(main_fsa_current_state >= S17) then
                            mem1_to_store <= final_value;
                            mem2_to_store <= mem1_to_store;
                            mem_data_signal <= mem2_to_store;
                        end if;
                    end if;   
                end process;
                
                --done signal commutation and synchronization
                process(i_clk, i_rst)
                begin
                    if(i_rst = '1') then
                        done_signal <= '0';
                    elsif(rising_edge(i_clk)) then
                        if(written_count = unsigned(k_length) and main_fsa_current_state = S18) then
                            done_signal <= '1';
                        elsif(i_start = '0') then
                            done_signal <= '0';
                        end if;

                    end if;
                end process;
                
                o_done <= done_signal;
                o_mem_addr <= std_logic_vector(to_use_addr);
                o_mem_data <= mem_data_signal;
                o_mem_we <= mem_we_signal;
                o_mem_en <= mem_en_signal; 
                
                 
end Behavioral;
