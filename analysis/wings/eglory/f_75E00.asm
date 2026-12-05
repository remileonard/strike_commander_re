075E00  push   ebp
075E01  mov    ebp, esp
075E03  sub    esp, 4
075E06  mov    edx, dword ptr [ebp + 8]
075E09  mov    eax, dword ptr [edx + 0xf4]
075E0F  mov    dword ptr [ebp - 4], eax
075E12  mov    ecx, dword ptr [edx]
075E14  mov    eax, dword ptr [ebp - 4]
075E17  mov    ecx, dword ptr [ecx + 0x78]
075E1A  sar    eax, 8
075E1D  add    eax, dword ptr [ecx + 0x3c]
075E20  add    eax, dword ptr [edx + 4]
075E23  mov    dword ptr [ebp - 4], eax
075E26  mov    eax, dword ptr [ebp - 4]
075E29  mov    esp, ebp
075E2B  pop    ebp
075E2C  ret    
075E2D  nop    
075E2E  nop    
075E2F  nop    
075E30  mov    eax, dword ptr [esp + 4]
075E34  add    eax, 0x44
075E37  ret    
