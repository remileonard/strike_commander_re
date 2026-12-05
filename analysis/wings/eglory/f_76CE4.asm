076CE4  push   ebp
076CE5  mov    ebp, esp
076CE7  sub    esp, 0x18
076CEA  push   edi
076CEB  push   esi
076CEC  mov    esi, dword ptr [ebp + 8]
076CEF  sub    esp, 0xc
076CF2  mov    eax, dword ptr [esi]
076CF4  cmp    byte ptr [eax + 0x64], 0xff
076CF8  je     0x76e00
076CFE  cmp    byte ptr [0xb0018], 0
076D05  jne    0x76df7
076D0B  mov    eax, dword ptr [esi + 0xd4]
076D11  mov    dword ptr [ebp - 4], eax
076D14  mov    eax, dword ptr [ebp - 4]
076D17  test   eax, eax
076D19  jge    0x76d20
076D1B  neg    eax
076D1D  mov    dword ptr [ebp - 4], eax
076D20  mov    ecx, dword ptr [esi + 8]
076D23  mov    dword ptr [ebp - 0x10], ecx
076D26  mov    eax, dword ptr [esi + 0xc]
076D29  mov    dword ptr [ebp - 0xc], eax
076D2C  mov    dword ptr [esp], ecx
076D2F  mov    dword ptr [esp + 4], eax
076D33  mov    dword ptr [esp + 8], 0
076D3B  call   0x15fcc
076D40  mov    dword ptr [ebp - 0x18], eax
076D43  mov    edx, dword ptr [esi + 0x88]
076D49  mov    ecx, dword ptr [esi + 0x10]
076D4C  cmp    byte ptr [0xbcc61], 0
076D53  je     0x76e10
076D59  mov    edi, dword ptr [esi]
076D5B  cmp    dword ptr [0xbd9c0], edi
076D61  jne    0x76e10
076D67  shl    edx, 1
076D69  neg    edx
076D6B  cmp    ecx, edx
076D6D  jle    0x76e00
076D73  xor    ecx, ecx
076D75  mov    cl, byte ptr [esi + 0x90]
076D7B  shl    ecx, 9
076D7E  cmp    dword ptr [ebp - 4], ecx
076D81  jge    0x76e00
076D83  xor    ecx, ecx
076D85  mov    edx, dword ptr [esi + 0xd8]
076D8B  mov    cl, byte ptr [esi + 0x91]
076D91  shl    ecx, 9
076D94  cmp    edx, ecx
076D96  jge    0x76e00
076D98  xor    ecx, ecx
076D9A  mov    cl, byte ptr [esi + 0x92]
076DA0  shl    ecx, 9
076DA3  neg    ecx
076DA5  cmp    edx, ecx
076DA7  jle    0x76e00
076DA9  mov    ecx, dword ptr [esi + 0x8c]
076DAF  shl    ecx, 1
076DB1  cmp    eax, ecx
076DB3  jge    0x76e00
076DB5  test   byte ptr [esi + 0x104], 4
076DBC  jne    0x76e00
076DBE  cmp    byte ptr [esi + 0xdc], 0
076DC5  jne    0x76e00
076DC7  add    edi, 0x18
076DCA  mov    eax, dword ptr [0xaeb14]
076DCF  mov    dword ptr [esp], eax
076DD2  mov    dword ptr [esp + 4], edi
076DD6  call   0x8d90c
076DDB  cmp    al, 1
076DDD  je     0x76df7
076DDF  cmp    al, 2
076DE1  je     0x76df7
076DE3  cmp    al, 0xae
076DE5  jb     0x76deb
076DE7  cmp    al, 0xb3
076DE9  jbe    0x76df7
076DEB  cmp    al, 0xe0
076DED  jae    0x76e7c
076DF3  cmp    al, 0xf8
076DF5  jne    0x76e00
076DF7  mov    byte ptr [esi + 0x20], 1
076DFB  jmp    0x76e04
076DFD  nop    
076DFE  nop    
076DFF  nop    
076E00  mov    byte ptr [esi + 0x20], 0
076E04  mov    esi, dword ptr [ebp - 0x20]
076E07  mov    edi, dword ptr [ebp - 0x1c]
076E0A  mov    esp, ebp
076E0C  pop    ebp
076E0D  ret    
076E0E  nop    
076E0F  nop    
076E10  neg    edx
076E12  cmp    ecx, edx
076E14  jle    0x76e00
076E16  xor    ecx, ecx
076E18  mov    cl, byte ptr [esi + 0x90]
076E1E  shl    ecx, 8
076E21  cmp    dword ptr [ebp - 4], ecx
076E24  jge    0x76e00
076E26  xor    ecx, ecx
076E28  mov    edx, dword ptr [esi + 0xd8]
076E2E  mov    cl, byte ptr [esi + 0x91]
076E34  shl    ecx, 8
076E37  cmp    edx, ecx
076E39  jge    0x76e00
076E3B  xor    ecx, ecx
076E3D  mov    cl, byte ptr [esi + 0x92]
076E43  shl    ecx, 8
076E46  neg    ecx
076E48  cmp    edx, ecx
076E4A  jle    0x76e00
076E4C  cmp    eax, dword ptr [esi + 0x8c]
076E52  jge    0x76e00
076E54  test   byte ptr [esi + 0x104], 4
076E5B  jne    0x76e00
076E5D  cmp    byte ptr [esi + 0xdc], 0
076E64  jne    0x76e00
076E66  mov    eax, dword ptr [0xaeb14]
076E6B  mov    dword ptr [esp], eax
076E6E  mov    eax, dword ptr [esi]
076E70  add    eax, 0x18
076E73  mov    dword ptr [esp + 4], eax
076E77  jmp    0x76dd6
076E7C  cmp    al, 0xf1
076E7E  jbe    0x76df7
076E84  jmp    0x76df3
076E89  nop    
076E8A  nop    
076E8B  nop    
076E8C  push   ebp
076E8D  mov    ebp, esp
076E8F  sub    esp, 4
076E92  push   edi
076E93  push   esi
076E94  sub    esp, 8
076E97  mov    edi, dword ptr [ebp + 8]
076E9A  mov    eax, dword ptr [edi]
076E9C  mov    dword ptr [esp], eax
076E9F  mov    eax, dword ptr [eax + 0xc]
076EA2  call   dword ptr [eax + 0x40]
076EA5  mov    ecx, dword ptr [eax + 0xc]
076EA8  mov    dword ptr [edi + 8], ecx
076EAB  mov    ecx, dword ptr [eax + 0x10]
076EAE  mov    dword ptr [edi + 0xc], ecx
076EB1  mov    eax, dword ptr [eax + 0x14]
076EB4  mov    dword ptr [edi + 0x10], eax
076EB7  mov    eax, dword ptr [ebp + 0xc]
076EBA  mov    dword ptr [ebp - 4], eax
076EBD  mov    eax, dword ptr [edi + 8]
076EC0  mov    dword ptr [esp], eax
076EC3  mov    esi, dword ptr [ebp - 4]
076EC6  mov    dword ptr [esp + 4], esi
076ECA  call   0x15dab
076ECF  mov    dword ptr [edi + 8], eax
076ED2  mov    eax, dword ptr [edi + 0xc]
076ED5  mov    dword ptr [esp], eax
076ED8  mov    dword ptr [esp + 4], esi
076EDC  call   0x15dab
076EE1  mov    dword ptr [edi + 0xc], eax
076EE4  mov    eax, dword ptr [edi + 0x10]
076EE7  mov    dword ptr [esp], eax
076EEA  mov    dword ptr [esp + 4], esi
076EEE  call   0x15dab
076EF3  mov    dword ptr [edi + 0x10], eax
076EF6  mov    eax, dword ptr [ebp + 0x10]
076EF9  mov    byte ptr [eax + 0x3b], 0xa
076EFD  mov    esi, dword ptr [ebp - 0xc]
076F00  mov    edi, dword ptr [ebp - 8]
076F03  mov    esp, ebp
076F05  pop    ebp
076F06  ret    
