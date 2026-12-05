076898  push   ebp
076899  mov    ebp, esp
07689B  sub    esp, 0x10
07689E  push   edi
07689F  push   esi
0768A0  push   ebx
0768A1  lea    edi, [0xbee98]
0768A7  sub    esp, 8
0768AA  cmp    byte ptr [0xb0004], 0
0768B1  je     0x768ba
0768B3  mov    byte ptr [0xb0004], 0
0768BA  mov    esi, dword ptr [ebp + 8]
0768BD  test   byte ptr [esi + 0x104], 4
0768C4  je     0x768e8
0768C6  cmp    byte ptr [esi + 0xdc], 0
0768CD  jne    0x768e8
0768CF  mov    eax, dword ptr [esi + 0x100]
0768D5  mov    dword ptr [0xbee98], eax
0768DA  mov    dword ptr [esp], eax
0768DD  mov    eax, dword ptr [esi + 0x108]
0768E3  jmp    0x76975
0768E8  cmp    byte ptr [esi + 0x20], 0
0768EC  je     0x76910
0768EE  mov    eax, dword ptr [esi + 0xd4]
0768F4  neg    eax
0768F6  mov    dword ptr [ebp - 8], eax
0768F9  mov    dword ptr [ebp - 4], eax
0768FC  mov    eax, dword ptr [ebp - 4]
0768FF  mov    dword ptr [0xbee98], eax
076904  mov    dword ptr [esp], eax
076907  mov    eax, dword ptr [0xaeae4]
07690C  jmp    0x76975
07690E  nop    
07690F  nop    
076910  cmp    byte ptr [esi + 0xdc], 0
076917  je     0x76928
076919  mov    eax, dword ptr [esi + 0xe0]
07691F  shl    eax, 8
076922  mov    dword ptr [ebp - 8], eax
076925  jmp    0x76934
076927  nop    
076928  mov    eax, dword ptr [ebp + 0xc]
07692B  mov    eax, dword ptr [eax + 0x40]
07692E  shl    eax, 8
076931  mov    dword ptr [ebp - 8], eax
076934  mov    dword ptr [ebp - 4], eax
076937  mov    ecx, dword ptr [ebp - 4]
07693A  mov    eax, ecx
07693C  sar    eax, 3
07693F  shr    eax, 0x1c
076942  add    eax, ecx
076944  sar    eax, 4
076947  mov    dword ptr [ebp - 4], eax
07694A  mov    dword ptr [esp], esi
07694D  call   0x79b1c
076952  mov    eax, dword ptr [eax]
076954  mov    dword ptr [0xbee98], eax
076959  mov    dword ptr [esp], eax
07695C  mov    eax, dword ptr [ebp - 4]
07695F  mov    dword ptr [esp + 4], eax
076963  call   0x15dab
076968  mov    dword ptr [0xbee98], eax
07696D  mov    dword ptr [esp], eax
076970  mov    eax, dword ptr [0xbee24]
076975  mov    dword ptr [esp + 4], eax
076979  call   0x15dab
07697E  mov    dword ptr [0xbee98], eax
076983  mov    eax, dword ptr [esi + 0x80]
076989  mov    dword ptr [ebp - 4], eax
07698C  cmp    byte ptr [0xb0005], 0
076993  je     0x7699c
076995  mov    byte ptr [0xb0005], 0
07699C  mov    ebx, dword ptr [esi]
07699E  mov    cl, byte ptr [esi + 0x20]
0769A1  cmp    dword ptr [0xbd9c0], ebx
0769A7  jne    0x769c2
0769A9  test   cl, cl
0769AB  jne    0x769b7
0769AD  cmp    word ptr [0xaeaec], 0
0769B5  jne    0x769c2
0769B7  sub    edx, edx
0769B9  mov    dword ptr [ebp - 8], edx
0769BC  mov    dword ptr [0xbee9c], edx
0769C2  test   cl, cl
0769C4  jne    0x76b0a
0769CA  cmp    dword ptr [0xbd9c0], ebx
0769D0  jne    0x76b0a
0769D6  test   byte ptr [esi + 0x104], 8
0769DD  jne    0x769ec
0769DF  mov    dword ptr [0xbee9c], 0
0769E9  jmp    0x76a25
0769EB  nop    
0769EC  cmp    dword ptr [0xbee9c], 0x100
0769F6  jge    0x76a25
0769F8  mov    eax, dword ptr [0xaeae0]
0769FD  mov    ecx, dword ptr [0xbee98]
076A03  add    dword ptr [0xbee9c], eax
076A09  mov    eax, dword ptr [esi + 0x34]
076A0C  shl    eax, 4
076A0F  mov    dword ptr [ebp - 8], eax
076A12  mov    eax, dword ptr [esi + 0x30]
076A15  sub    ecx, dword ptr [ebp - 8]
076A18  sar    eax, 2
076A1B  mov    dword ptr [ebp - 8], eax
076A1E  add    eax, ecx
076A20  mov    dword ptr [0xbee98], eax
076A25  cmp    byte ptr [0xbfdd8], 0
076A2C  je     0x76aa2
076A2E  mov    dword ptr [esp], esi
076A31  call   0x75064
076A36  mov    eax, dword ptr [eax]
076A38  mov    dword ptr [ebp - 8], eax
076A3B  mov    eax, dword ptr [ebp - 8]
076A3E  mov    dword ptr [esp], eax
076A41  mov    eax, dword ptr [esi + 0xc8]
076A47  mov    dword ptr [esp + 4], eax
076A4B  call   0x15dab
076A50  mov    dword ptr [ebp - 8], eax
076A53  test   byte ptr [esi + 0x104], 8
076A5A  je     0x76a95
076A5C  shl    dword ptr [ebp - 8], 0x10
076A60  mov    eax, dword ptr [esi + 0x30]
076A63  mov    dword ptr [ebp - 0xc], eax
076A66  mov    eax, dword ptr [esi + 0x100]
076A6C  sar    eax, 2
076A6F  cmp    dword ptr [ebp - 0xc], eax
076A72  jle    0x76a77
076A74  mov    dword ptr [ebp - 0xc], eax
076A77  mov    eax, dword ptr [ebp - 0xc]
076A7A  mov    dword ptr [esp], eax
076A7D  mov    eax, dword ptr [esi + 0xc4]
076A83  mov    dword ptr [esp + 4], eax
076A87  call   0x15dab
076A8C  shl    eax, 8
076A8F  mov    dword ptr [ebp - 0xc], eax
076A92  add    dword ptr [ebp - 8], eax
076A95  mov    eax, dword ptr [0xbee98]
076A9A  sub    eax, dword ptr [ebp - 8]
076A9D  mov    dword ptr [0xbee98], eax
076AA2  cmp    byte ptr [0xbfdf4], 0
076AA9  je     0x76b07
076AAB  mov    eax, dword ptr [esi + 0x64]
076AAE  mov    dword ptr [ebp - 0xc], eax
076AB1  mov    dword ptr [esp], eax
076AB4  mov    eax, dword ptr [esi + 0xa8]
076ABA  mov    dword ptr [esp + 4], eax
076ABE  call   0x15dab
076AC3  mov    dword ptr [ebp - 0xc], eax
076AC6  mov    eax, dword ptr [esi + 0x64]
076AC9  mov    dword ptr [ebp - 8], eax
076ACC  mov    dword ptr [esp], eax
076ACF  mov    eax, dword ptr [esi + 0xac]
076AD5  mov    dword ptr [esp + 4], eax
076AD9  call   0x15dab
076ADE  mov    dword ptr [ebp - 8], eax
076AE1  cmp    dword ptr [0xbee98], 0
076AE8  jge    0x76af8
076AEA  mov    eax, dword ptr [ebp - 4]
076AED  sub    eax, dword ptr [ebp - 0xc]
076AF0  mov    dword ptr [ebp - 4], eax
076AF3  jmp    0x76afe
076AF5  nop    
076AF6  nop    
076AF7  nop    
076AF8  mov    eax, dword ptr [ebp - 0xc]
076AFB  add    dword ptr [ebp - 4], eax
076AFE  mov    eax, dword ptr [ebp - 8]
076B01  add    dword ptr [0xbee98], eax
076B07  mov    eax, dword ptr [ebp - 4]
076B0A  mov    ecx, dword ptr [0xbee98]
076B10  sub    ecx, dword ptr [esi + 0x30]
076B13  mov    dword ptr [0xbee98], ecx
076B19  mov    ecx, dword ptr [0xbee98]
076B1F  cmp    ecx, eax
076B21  jg     0x76b29
076B23  neg    eax
076B25  cmp    ecx, eax
076B27  jge    0x76b2e
076B29  mov    dword ptr [0xbee98], eax
076B2E  mov    eax, edi
076B30  mov    ebx, dword ptr [ebp - 0x1c]
076B33  mov    esi, dword ptr [ebp - 0x18]
076B36  mov    edi, dword ptr [ebp - 0x14]
076B39  mov    esp, ebp
076B3B  pop    ebp
076B3C  ret    
