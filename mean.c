#include <stdio.h>
#include <time.h>
#include <windows.h>
//Global variables
DWORD IDThread;
int start[10];
int length;
int elementsPerThread;
int sum[1000];
int r[1000];
HANDLE hThreads[10];
//Function for the thread
DWORD SecondaryThread(LPDWORD start){
    int index= *start;
    sum[index] = 0;
    int init= index * elementsPerThread;
    int end = init + elementsPerThread;
    for (int i = init; i < end; i++) {
        sum[index] += r[i];
    }
    printf("Thread %d ID:%d. Sum:%d\n",index,GetCurrentThreadId(),sum[index]);
    return 0;
}

int main(int argc, char *argv[]){
    char exe2[10000]="";
    //Check if two arguments have been introduced
    if (argc != 3){
        int num;
        int n=0;
        for (num = strlen(argv[0])-1; num >= 0; num--) {
            if (argv[0][num] == '\\') break;
            exe2[n++] = argv[0][num];
        }
        exe2[n] = '\0';
        for (int i=n-1; i >= 0; i--) {
            printf("%c",exe2[i]);
        }
        printf(" ");
        for (int i = 1;i < argc;i++) {
            printf("%s ",argv[i]);
        }
        exit(1);
    }
    int N = atoi(argv[1]);//Number of threads
    length = atoi(argv[2]);//Length of the chain
    //Checking that the parameters introduced fulfill the conditions
    if(N>10) {
        printf("%d is greater than 10", N);
        exit(1);
    }
    if(length<N) {
        printf("%d is smaller than N", length);
        exit(1);
    }
    if(length%N!=0) {
        printf("%d is not a multiple of N", length);
        exit(1);
    }
    printf("Identifier of the primary thread (ID %d)\n", GetCurrentThreadId());
    //Creation of a chain of randoms numbers
    srand(time(NULL));
    printf("Numbers of the chain: %d\n", length);
    for (int i = 0; i < length; i++) {
        r[i] = rand() % 100;
        printf("%d ",r[i]);
    }
    printf("\n");
    elementsPerThread = length / N;

    //Creating N threads
    for (int i=0; i<N; i++) {
        start[i]=i;
        hThreads[i] = CreateThread(NULL, 0,(LPTHREAD_START_ROUTINE)SecondaryThread,&start[i],0, &IDThread);
    }
    //Waiting for each thread to finish
    WaitForMultipleObjects(N, hThreads, TRUE, INFINITE);
    double totalSum=0;
    for (int i=0; i<N; i++) {
        totalSum+=sum[i];
    }
    printf("The average of the chain of integers is: %.2f\n", totalSum/length);
    printf("Identifier of the primary thread (ID %d)\n", GetCurrentThreadId());
    //Closing the threads
    for (int i=0; i<N; i++) {
        CloseHandle(hThreads[i]);
    }
    return 0;
}