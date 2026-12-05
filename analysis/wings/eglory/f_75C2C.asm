075C2C  push   ebp
075C2D  mov    ebp, esp
075C2F  sub    esp, 4
075C32  push   edi
075C33  push   esi
075C34  sub    esp, 8
075C37  lea    edi, [0xbee6c]
075C3D  cmp    byte ptr [0xaffff], 0
075C44  je     0x75c4d
075C46  mov    byte ptr [0xaffff], 0
075C4D  mov    esi, dword ptr [ebp + 8]
075C50  mov    al, byte ptr [ebp + 0xc]
075C53  mov    byte ptr [esi + 0x68], al
075C56  mov    eax, dword ptr [esi + 0x60]
075C59  mov    dword ptr [0xbee6c], eax
075C5E  cmp    dword ptr [esi + 0x70], 0x1400
075C65  jle    0x75c80
075C67  mov    eax, dword ptr [0xbee6c]
075C6C  mov    dword ptr [esp], eax
075C6F  mov    eax, dword ptr [esi + 0x70]
075C72  mov    dword ptr [esp + 4], eax
075C76  call   0x15d98
075C7B  jmp    0x75c91
075C7D  nop    
075C7E  nop    
075C7F  nop    
075C80  mov    ecx, 0x14
075C85  mov    eax, dword ptr [0xbee6c]
075C8A  mov    edx, eax
075C8C  sar    edx, 0x1f
075C8F  idiv   ecx
075C91  mov    dword ptr [0xbee6c], eax
075C96  mov    eax, dword ptr [0xbee6c]
075C9B  mov    dword ptr [esp], eax
075C9E  mov    eax, dword ptr [esi + 0x64]
075CA1  mov    dword ptr [esp + 4], eax
075CA5  call   0x15dab
075CAA  mov    dword ptr [0xbee6c], eax
075CAF  mov    ecx, dword ptr [0xbee6c]
075CB5  test   ecx, ecx
075CB7  jge    0x75cc8
075CB9  mov    dword ptr [0xbee6c], 0
075CC3  jmp    0x75cf8
075CC5  nop    
075CC6  nop    
075CC7  nop    
075CC8  mov    eax, dword ptr [0xbd9c0]
075CCD  cmp    dword ptr [esi], eax
075CCF  jne    0x75cf8
075CD1  cmp    byte ptr [0xbcc67], 0
075CD8  je     0x75cf8
075CDA  cmp    dword ptr [esi + 0x5c], 0x4600
075CE1  jne    0x75cec
075CE3  mov    eax, ecx
075CE5  sar    eax, 1
075CE7  jmp    0x75cf1
075CE9  nop    
075CEA  nop    
075CEB  nop    
075CEC  mov    eax, ecx
075CEE  sar    eax, 3
075CF1  add    eax, ecx
075CF3  mov    dword ptr [0xbee6c], eax
075CF8  mov    eax, edi
075CFA  mov    esi, dword ptr [ebp - 0xc]
075CFD  mov    edi, dword ptr [ebp - 8]
075D00  mov    esp, ebp
075D02  pop    ebp
075D03  ret    
