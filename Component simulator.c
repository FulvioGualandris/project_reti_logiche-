#include <stdio.h>
#include <stdlib.h>

#define BYTE_DIM 8 

int main(){
	int K;
	int S;
	int C_ord_3[7], C_ord_5[7];

	int input_count;
	int data = 0;
	int f3_reg[5], f5_reg[7];
	int final_sum = 0, final_res = 0;
	int i=0;
	int t1, t2, t3, t4;
	int written_count = 0;

	//Initialization phase
	K = 0;
	for(i=0; i < 7; i++){
		C_ord_3[i] = 0;
		C_ord_5[i] = 0;
		if(i < 5){
			f3_reg[i] = 0;
		}
		if(i < 7){
			f5_reg[i] = 0;
		}
	}
	input_count = 1;

	while(1){
		if(scanf("%d", & data) != 1){
			if(K > (written_count)){
				data = 0;
			}else{
				printf("\n");
				return 0;
			}
		}
			if(input_count == 1){
				K = data;
			//S lsb acquisition
			}else if(input_count == 2){
				if(data%2 == 0){
					data = 0;
				}else{
					data = 1;
				}
				S = data;
			//C coefficients acquisition
			}else if(input_count < 17){
				if(input_count < 10){
					C_ord_3[input_count-3] = data;
				}else{
					C_ord_5[input_count-10] = data;
				}
			}
			//Words acquisition
			else{
				if(input_count == 17){
					//Print K1, K2, S, coefficients
					printf("%d\n %d\n", K, S);
					for(i=0; i<14; i++){
						if(i < 7){
							printf("%d, ", C_ord_3[i]);
						}else{
							printf("%d, ", C_ord_5[i-7]);
						}
					}
					printf("\n");
				}
				if(S == 0){
					//Shifting phase
					f3_reg[4] = f3_reg[3];
					f3_reg[3] = f3_reg[2];
					f3_reg[2] = f3_reg[1];
					f3_reg[1] = f3_reg[0];
					f3_reg[0] = data;

					//Multiplication and sum phase
					for(i=0; i<5; i++){
						final_sum += f3_reg[i] * C_ord_3[5-i];
					}
					if(input_count >= 19){
						t1 = (final_sum >> 4);
						if (t1 < 0) 
							t1 += 1;
						t2 = (final_sum >> 6);   
						if (t2 < 0) 
							t2 += 1;
						t3 = (final_sum >> 8);   
						if (t3 < 0) 
							t3 += 1;
						t4 = (final_sum >> 10);  
						if (t4 < 0) 
							t4 += 1;

						final_res = t1 + t2 + t3 + t4;
						if(final_res >= 127){
							final_res = 127;
						}else if(final_res <= -128){
							final_res = -128;
						}
						printf("%d, ", final_res);
						written_count++;
					}
				}else{
					//Shifting phase
					f5_reg[6] = f5_reg[5];
					f5_reg[5] = f5_reg[4];
					f5_reg[4] = f5_reg[3];
					f5_reg[3] = f5_reg[2];
					f5_reg[2] = f5_reg[1];
					f5_reg[1] = f5_reg[0];
					f5_reg[0] = data;

					//Multiplication and sum phase
					for(i=0; i<7; i++){
						final_sum += f5_reg[i] * C_ord_5[i];
					}
					if(input_count >= 20){
						t1 = (final_sum >> 6);   
						if (t1 < 0)
							t1 += 1;
						t2 = (final_sum >> 10);  
						if (t2 < 0)
					   		t2 += 1;

						final_res = t1 + t2;
						if(final_res >= 127){
							final_res = 127;
						}else if(final_res <= -128){
							final_res = -128;
						}
						printf("%d, ", final_res);
						written_count++;
					}
				}
			}
			final_sum = 0;
			input_count++;
	}
}


/* first input sequence (tb2425):
	24 0 0 -1 8 0 -8 1 0 1 -9 45 0 -45 9 -1 32 -24 -35 0 46 -54 -39 -22 -53 -47  12 11  11 45 -30 -14 -35 -25 -19 -35 -41 -61 -24 -62
	expected output:
	11,  43, -13, -54, 33,  53, -28,   8,  18, -38, -31,  7, -24, 23,  33,  -1,   7, -11,   5,  10,  15, -12,   3, -10
*/

/* second input sequence (tb_intermedi_negativi):
	7 1 0 -1 8 0 -8 1 0 -128 -128 -128 -128 -128 -128 -128 127 127 127 127 127 127 127
	expected output:
	-128, -128, -128, -128, -128, -128, -128
*/

/* third input sequence (tb_intermedi_positivi):
	7 1 0 -1 8 0 -8 1 0 -128 -128 -128 -128 -128 -128 -128 -128 -128 -128 -128 -128 -128 -128
	expected output:
	127, 127, 127, 127, 127, 127, 127

*/

/* fourth input sequence:
	
	expected output:

*/

/* fifth input sequence:

	expected output:

*/