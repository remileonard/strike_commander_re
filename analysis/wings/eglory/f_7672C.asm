07672C  push   ebp
07672D  mov    ebp, esp
07672F  sub    esp, 0x18
076732  push   esi
076733  mov    esi, dword ptr [ebp + 8]
076736  sub    esp, 8
076739  mov    al, byte ptr [esi + 0xdc]
07673F  test   byte ptr [esi + 0x104], 4
076746  je     0x76758
076748  test   al, al
07674A  jne    0x76758
07674C  mov    dword ptr [esi + 0x50], 0
076753  jmp    0x76858
076758  test   al, al
07675A  je     0x7676c
07675C  mov    eax, dword ptr [esi + 0xe8]
076762  shl    eax, 8
076765  mov    dword ptr [ebp - 8], eax
076768  jmp    0x76778
07676A  nop    
07676B  nop    
07676C  mov    eax, dword ptr [ebp + 0xc]
07676F  mov    eax, dword ptr [eax + 0x3c]
076772  shl    eax, 8
076775  mov    dword ptr [ebp - 8], eax
076778  mov    dword ptr [ebp - 4], eax
07677B  mov    eax, dword ptr [ebp - 4]
07677E  mov    ecx, eax
076780  sar    ecx, 3
076783  shr    ecx, 0x1c
076786  add    ecx, eax
076788  sar    ecx, 4
07678B  xor    eax, eax
07678D  mov    dword ptr [ebp - 4], ecx
076790  mov    al, byte ptr [esi + 0xa4]
076796  shl    eax, 8
076799  mov    dword ptr [ebp - 8], eax
07679C  mov    dword ptr [esi + 0x50], eax
07679F  mov    eax, dword ptr [esi + 0x50]
0767A2  mov    dword ptr [esp], eax
0767A5  mov    dword ptr [esp + 4], ecx
0767A9  call   0x15dab
0767AE  mov    dword ptr [esi + 0x50], eax
0767B1  mov    eax, dword ptr [esi + 0x50]
0767B4  mov    dword ptr [esp], eax
0767B7  mov    eax, dword ptr [0xbee20]
0767BC  mov    dword ptr [esp + 4], eax
0767C0  call   0x15dab
0767C5  mov    dword ptr [esi + 0x50], eax
0767C8  cmp    byte ptr [esi + 0x20], 0
0767CC  jne    0x76858
0767D2  mov    eax, dword ptr [esi]
0767D4  cmp    dword ptr [0xbd9c0], eax
0767DA  jne    0x76858
0767DC  cmp    byte ptr [0xbfdd4], 0
0767E3  je     0x76858
0767E5  mov    eax, dword ptr [esi + 0xc0]
0767EB  mov    dword ptr [ebp - 0xc], eax
0767EE  mov    eax, dword ptr [esi + 0xd4]
0767F4  mov    dword ptr [ebp - 0x10], eax
0767F7  mov    eax, dword ptr [esi + 0xd8]
0767FD  mov    dword ptr [ebp - 0x14], eax
076800  mov    eax, dword ptr [ebp - 0x10]
076803  mov    dword ptr [esp], eax
076806  call   0x15e0e
07680B  mov    dword ptr [ebp - 0x10], eax
07680E  mov    dword ptr [esp], eax
076811  mov    dword ptr [esp + 4], eax
076815  call   0x15dab
07681A  mov    dword ptr [ebp - 0x10], eax
07681D  mov    eax, dword ptr [ebp - 0x14]
076820  mov    dword ptr [esp], eax
076823  call   0x15e0e
076828  mov    dword ptr [ebp - 0x14], eax
07682B  mov    eax, dword ptr [ebp - 0xc]
07682E  mov    dword ptr [esp], eax
076831  mov    eax, dword ptr [ebp - 0x10]
076834  mov    dword ptr [esp + 4], eax
076838  call   0x15dab
07683D  mov    dword ptr [ebp - 0xc], eax
076840  mov    dword ptr [esp], eax
076843  mov    eax, dword ptr [ebp - 0x14]
076846  mov    dword ptr [esp + 4], eax
07684A  call   0x15dab
07684F  mov    ecx, dword ptr [esi + 0x50]
076852  lea    eax, [ecx + eax*2]
076855  mov    dword ptr [esi + 0x50], eax
076858  mov    esi, dword ptr [ebp - 0x1c]
07685B  mov    esp, ebp
07685D  pop    ebp
07685E  ret    
