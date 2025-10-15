#file name: example.txt

.globl __start

.rodata
  # Open flags
  O_RDWR:  .word 0b0000100
  O_CREAT: .word 0b0100000

  # Depends on each computer where example.txt exits
    
  msg1: .asciz "** The number of integers contained in the file: "
  msg2: .asciz "** The sorted integers are as follows:"
  msg3: .asciz "** Program terminated normally."
  
.data
  Input: .space 1024
  Array: .space 1024
  
.text
__start: 
# Open the file
li a0, 13
la a1, path
lw a2, O_RDWR  # load O_RDWR open flag
lw t0, O_CREAT # load O_CREAT open flag
or a2, a2, t0  # set a2 = O_RDWR | O_CREAT
ecall         
mv t1, a0 

# Read contents in the file
li a0, 14 # ecall num 14: read file
mv a1, t1    
la a2, Input
li a3, 1024
ecall          

#close file
li a0, 16 # ecall num 16: close file
mv a1, t1    
ecall          
  
li a0, 11
li a1, '\n'
ecall

li t2, 0 #t2:index 0
Print:
    la t0, Input  #load address of Input
    add t0, t0, t2 # Input[t2]
    lb t3, 0(t0) #load byte from Input
    beq t3, x0, Count_int # If the byte is null go to count int
    #Print as char
    li a0, 11      
    mv a1, t3  
    ecall      
    
    addi t2, t2, 1 #index++
    j Print  

Count_int: # Next part
    li a0, 11
    li a1, '\n'
    ecall  
   # j Initialize_num
     
# Initialize_num:
    li s0, 1 # negative, if there is - then it would be -1        
    li s1, 0 # bool isInt 
    li s2, 0 #index  
    li s3, 0 #position    
    li s4, 0 # temp 
    j Check_int 
  
Check_int:
    la t4, Input  #load address of Input
    add t4, t4, s2 # Input[t2]
    lb t3, 0(t4) #load byte from Input
    beq t3, x0, End # If the byte is null go to sort part
    
    # check the byte
    li t5, 10 # ASCII newline
    beq t3, t5, Bool_isInt
    
    li t5, 32 # ASCII space
    beq t3, t5, Bool_isInt
    
    li t5, 45# ASCIi -
    beq t3, t5, Negative
    
    li t5, 48 # ASCII 0
    bge t3, t5, Check_upper
    
    addi s2, s2, 1 # index++
    j Check_int
    
Check_upper:
    li t5, 57 # ASCII 9
    ble t3, t5, Digits
    
    addi s2, s2, 1 # index++
    j Check_int
    
Digits:
    li t5, 10 # for get decimal int
    li t6, 48 # ASCII 0
    sub t3, t3, t6 
    #if t3 has 3 :51 in ASCII, 51-48=3, get 3 as int
    mul s4, s4, t5  #multi s4 by 10
    add s4, s4, t3  #Add all integer value
    li s1, 1 # int should be stored
    
    addi s2, s2, 1 # index++
    j Check_int

Bool_isInt: #isInt = 1
    bne s1, x0, Store_int # check int is ready
    #isInt=1, go to store the int
    #isInt= 0, there is no int to store
    addi s2, s2, 1 # index++
    j Check_int

Store_int:    
    mul s4, s4, s0  # if -1 then will be negative num
    slli t5, s3, 2  # s3*4 
    
    la t0, Array   # Load to Array
    add t0, t0, t5 
    sw s4, 0(t0) #store the int to Array
    addi s3, s3, 1# Position 1++
    # Reset the num
    li s4, 0  
    li s0, 1   
    li s1, 0
    
    addi s2, s2, 1 # index++
    j Check_int
    
Negative:
    li s0, -1      
    li s1, 1 
    
    addi s2, s2, 1 # index++
    j Check_int  

End:
    beq s7, x0, Print_count
    mul s4, s4, s0  # if -1 then will be negative num
    slli t5, s3, 2  # s3*4 
    
    la t0, Array   # Load to Array
    add t0, t0, t5 
    sw s4, 0(t0) #store the int to Array
    addi s3, s3, 1# Position 1++ and num of int

Print_count:
    li a0, 4        
    la a1, msg1    
    ecall          

    li a0, 1       
    mv a1, s3       
    ecall          

    li a0, 11
    li a1, '\n'
    ecall

    li a0, 4       
    la a1, msg2   
    ecall         

    li a0, 11
    li a1, '\n'
    ecall

Bubble_sort:
    mv t1, s3 # n:t1:array size
    addi t1, t1, -1 # position 0-64
    li t0, 0 # position 
    li t2, 0 # i   
  
  #
# int n = array.size();
 #   for (int i = 0; i < n-1; i++) Outer{
#        for (int j = 0; j < n-i-1; j++) Inner{
 #           if (array[j] > array[j+1]) {
 #           Swap array[j]s1 and array[j+1]s2
 #               int temp = array[j];
 #               array[j] = array[j+1];
 #               array[j+1] = temp; } }}

Outer:
    sub t0, t1, t2 # n-i
    li t3, 0 # j
    bltu t2, t0, Inner # if i < n, go Inner

Inner:
    slli t0, t3, 2
    la t4, Array  
    add t0, t0, t4  
  
    lw s1, 0(t0)# array[j]    
    lw s2, 4(t0)#array[j+1] 4/4=1
    blt s2, s1, Swap 
  
    sub t0, t1, t2 # n-i
    addi t3, t3, 1 #j++
    blt t3, t0, Inner #if j < n-i-1, go Inner
    addi t2, t2, 1 # i++
    blt t2, t1, Outer #i < n-1, go Outer
    j Print_bubble
  
Swap:
    sw s2, 0(t0)     
    sw s1, 4(t0)

    sub t0, t1, t2 # n-i
    addi t3, t3, 1 #j++
    blt t3, t0, Inner #if j < n-i-1, go Inner
    addi t2, t2, 1 # i++
    blt t2, t1, Outer #i < n-1, go Outer

Print_bubble:
    li t0, 0 #index=0
    li t1, 0 #count=0 count num of int in line
    j Output
    
Newline: # only 20 int for one line
    li a0, 11
    li a1, '\n'
    ecall      
  
    #reset the count
    li t1, 0           
    j Output
  
Output:
    slli t2, t0, 2   
    la t3, Array     
    add t2, t3, t2 
    lw t4, 0(t2)
    
    #if count reach to 20 print a newline
    li s1, 20       
    beq t1, s1, Newline 

    li a0, 1
    mv a1, t4
    ecall
  
    li a0, 11
    li a1, ' '
    ecall

    addi t1, t1, 1 # count++
    addi t0, t0, 1 # index++
    bltu t0, s3, Output#until t0<s3 continue the loop
    j Exit

Exit:
    li a0, 11
    li a1, '\n'
    ecall            

    li a0, 4         
    la a1, msg3     
    ecall            

    li a0, 10     
    ecall