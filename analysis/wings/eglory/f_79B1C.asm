079B1C  push   ebp
079B1D  mov    ebp, esp
079B1F  sub    esp, 0x1c
079B22  push   edi
079B23  push   esi
079B24  push   ebx
079B25  sub    esp, 0xc
079B28  sub    ebx, ebx
079B2A  cmp    byte ptr [0xb0009], 0
079B31  je     0x79b3a
079B33  mov    byte ptr [0xb0009], 0
079B3A  mov    edi, dword ptr [ebp + 8]
079B3D  mov    eax, dword ptr [edi + 0x70]
079B40  mov    dword ptr [ebp - 4], eax
079B43  mov    dword ptr [esp], edi
079B46  call   0x7588c
079B4B  mov    esi, eax
079B4D  mov    dword ptr [esp], edi
079B50  call   0x758d4
079B55  mov    ecx, dword ptr [esi]
079B57  mov    dword ptr [ebp - 0x10], ecx
079B5A  mov    eax, dword ptr [eax]
079B5C  mov    dword ptr [ebp - 0xc], eax
079B5F  mov    dword ptr [esp], ecx
079B62  mov    dword ptr [esp + 4], eax
079B66  mov    dword ptr [esp + 8], ebx
079B6A  call   0x15fcc
079B6F  mov    dword ptr [ebp - 0x18], eax
079B72  xor    ecx, ecx
079B74  mov    dword ptr [ebp - 0x14], eax
079B77  mov    edx, dword ptr [edi + 0x100]
079B7D  mov    dword ptr [0xbeeb8], edx
079B83  mov    cl, byte ptr [edi + 0x84]
079B89  shl    ecx, 8
079B8C  mov    dword ptr [ebp - 0x18], ecx
079B8F  mov    ecx, dword ptr [ebp - 0x18]
079B92  add    ecx, 0xfffffb00
079B98  mov    dword ptr [ebp - 0x18], ecx
079B9B  cmp    eax, ecx
079B9D  jle    0x79bc3
079B9F  mov    eax, dword ptr [ebp - 0x14]
079BA2  sub    eax, dword ptr [ebp - 0x18]
079BA5  mov    dword ptr [ebp - 0x14], eax
079BA8  add    dword ptr [ebp - 0x14], 0x100
079BAF  mov    dword ptr [esp], edx
079BB2  mov    eax, dword ptr [ebp - 0x14]
079BB5  mov    dword ptr [esp + 4], eax
079BB9  call   0x15d98
079BBE  mov    dword ptr [0xbeeb8], eax
079BC3  mov    eax, dword ptr [edi + 0x94]
079BC9  cmp    dword ptr [ebp - 4], eax
079BCC  jge    0x79bfe
079BCE  mov    eax, dword ptr [0xbeeb8]
079BD3  mov    dword ptr [esp], eax
079BD6  mov    eax, dword ptr [ebp - 4]
079BD9  mov    dword ptr [esp + 4], eax
079BDD  call   0x15dab
079BE2  mov    dword ptr [0xbeeb8], eax
079BE7  mov    dword ptr [esp], eax
079BEA  mov    eax, dword ptr [edi + 0x94]
079BF0  mov    dword ptr [esp + 4], eax
079BF4  call   0x15d98
079BF9  mov    dword ptr [0xbeeb8], eax
079BFE  lea    eax, [0xbeeb8]
079C04  mov    ebx, dword ptr [ebp - 0x28]
079C07  mov    esi, dword ptr [ebp - 0x24]
079C0A  mov    edi, dword ptr [ebp - 0x20]
079C0D  mov    esp, ebp
079C0F  pop    ebp
079C10  ret    
079C11  nop    
079C12  nop    
079C13  nop    
079C14  mov    eax, dword ptr [esp + 4]
079C18  ret    
