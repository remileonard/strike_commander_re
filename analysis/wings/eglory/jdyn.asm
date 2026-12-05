07A24C  push   ebp
07A24D  mov    ebp, esp
07A24F  sub    esp, 8
07A252  push   edi
07A253  push   esi
07A254  sub    esp, 0xc
07A257  mov    edi, dword ptr [ebp + 8]
07A25A  mov    dword ptr [esp], edi
07A25D  call   0x79e24
07A262  mov    esi, dword ptr [ebp + 0xc]
07A265  mov    dword ptr [esp], esi
07A268  mov    dword ptr [esp + 4], 0x4e59444a
07A270  mov    dword ptr [esp + 8], 0
07A278  call   0x90874
07A27D  test   eax, eax
07A27F  je     0x7a464
07A285  mov    dword ptr [esp], esi
07A288  call   0x8efc8
07A28D  shl    eax, 8
07A290  mov    dword ptr [edi + 0xf0], eax
07A296  mov    dword ptr [esp], esi
07A299  call   0x8efc8
07A29E  shl    eax, 8
07A2A1  mov    dword ptr [edi + 0x74], eax
07A2A4  mov    dword ptr [esp], esi
07A2A7  call   0x8efc8
07A2AC  shl    eax, 8
07A2AF  mov    dword ptr [edi + 0xf8], eax
07A2B5  mov    dword ptr [esp], esi
07A2B8  call   0x8efc8
07A2BD  shl    eax, 8
07A2C0  mov    dword ptr [edi + 0x78], eax
07A2C3  mov    dword ptr [esp], esi
07A2C6  call   0x8efc8
07A2CB  mov    dword ptr [edi + 0x7c], eax
07A2CE  mov    dword ptr [esp], esi
07A2D1  call   0x8efc8
07A2D6  mov    dword ptr [edi + 0x80], eax
07A2DC  mov    dword ptr [esp], esi
07A2DF  call   0x8efc8
07A2E4  mov    dword ptr [edi + 0x100], eax
07A2EA  mov    dword ptr [esp], esi
07A2ED  call   0x8ef60
07A2F2  mov    byte ptr [edi + 0x84], al
07A2F8  mov    dword ptr [esp], esi
07A2FB  call   0x8ef60
07A300  mov    byte ptr [edi + 0x85], al
07A306  mov    dword ptr [esp], esi
07A309  call   0x8efc8
07A30E  mov    dword ptr [edi + 0x88], eax
07A314  mov    dword ptr [esp], esi
07A317  call   0x8efc8
07A31C  mov    dword ptr [edi + 0x8c], eax
07A322  mov    dword ptr [esp], esi
07A325  call   0x8ef60
07A32A  mov    byte ptr [edi + 0x90], al
07A330  mov    dword ptr [esp], esi
07A333  call   0x8ef60
07A338  mov    byte ptr [edi + 0x91], al
07A33E  mov    dword ptr [esp], esi
07A341  call   0x8ef60
07A346  mov    byte ptr [edi + 0x92], al
07A34C  mov    dword ptr [esp], esi
07A34F  call   0x8efc8
07A354  mov    dword ptr [edi + 0x94], eax
07A35A  mov    dword ptr [esp], esi
07A35D  call   0x8efc8
07A362  mov    dword ptr [edi + 0x98], eax
07A368  mov    dword ptr [ebp - 4], 0x280
07A36F  mov    eax, dword ptr [edi + 0x98]
07A375  mov    dword ptr [esp], eax
07A378  mov    eax, dword ptr [ebp - 4]
07A37B  mov    dword ptr [esp + 4], eax
07A37F  call   0x15dab
07A384  mov    dword ptr [edi + 0x98], eax
07A38A  mov    dword ptr [esp], esi
07A38D  call   0x8efc8
07A392  mov    dword ptr [edi + 0x9c], eax
07A398  mov    dword ptr [esp], esi
07A39B  call   0x8efc8
07A3A0  mov    dword ptr [edi + 0xa0], eax
07A3A6  mov    dword ptr [esp], esi
07A3A9  call   0x8ef60
07A3AE  mov    byte ptr [edi + 0xa4], al
07A3B4  mov    dword ptr [esp], esi
07A3B7  call   0x8ef60
07A3BC  mov    byte ptr [edi + 0xa5], al
07A3C2  mov    dword ptr [esp], esi
07A3C5  call   0x8ef60
07A3CA  mov    byte ptr [edi + 0xa6], al
07A3D0  mov    dword ptr [esp], esi
07A3D3  call   0x8efc8
07A3D8  mov    dword ptr [edi + 0xa8], eax
07A3DE  mov    dword ptr [esp], esi
07A3E1  call   0x8efc8
07A3E6  mov    dword ptr [edi + 0xac], eax
07A3EC  mov    dword ptr [esp], esi
07A3EF  call   0x8efc8
07A3F4  mov    dword ptr [edi + 0xc0], eax
07A3FA  mov    dword ptr [esp], esi
07A3FD  call   0x8efc8
07A402  mov    dword ptr [edi + 0xc4], eax
07A408  mov    dword ptr [esp], esi
07A40B  call   0x8efc8
07A410  mov    dword ptr [edi + 0xc8], eax
07A416  mov    dword ptr [esp], esi
07A419  call   0x8efc8
07A41E  mov    dword ptr [edi + 0xb4], eax
07A424  mov    dword ptr [esp], esi
07A427  call   0x8efc8
07A42C  mov    dword ptr [edi + 0xb8], eax
07A432  mov    dword ptr [esp], esi
07A435  call   0x8efc8
07A43A  mov    dword ptr [edi + 0xbc], eax
07A440  mov    dword ptr [esp], esi
07A443  call   0x8efc8
07A448  mov    dword ptr [edi + 0xb0], eax
07A44E  mov    dword ptr [esp], esi
07A451  call   0x8ef94
07A456  and    eax, 0xffff
07A45B  mov    dword ptr [edi + 0x118], eax
07A461  jmp    0x7a470
07A463  nop    
07A464  mov    dword ptr [esp], 0xa005
07A46B  call   0x94fc4
07A470  mov    esi, dword ptr [ebp - 0x10]
07A473  mov    edi, dword ptr [ebp - 0xc]
07A476  mov    esp, ebp
07A478  pop    ebp
07A479  ret    
07A47A  nop    
07A47B  nop    
07A47C  push   ebp
07A47D  mov    ebp, esp
07A47F  sub    esp, 0x80
07A485  push   edi
07A486  push   esi
07A487  push   ebx
07A488  mov    ebx, dword ptr [ebp + 8]
07A48B  sub    esp, 0x10
07A48E  mov    dword ptr [esp], ebx
07A491  mov    edi, dword ptr [ebp + 0xc]
07A494  mov    dword ptr [esp + 4], edi
07A498  call   0x75590
07A49D  sub    esi, esi
07A49F  mov    byte ptr [0xaff30], 0
07A4A6  mov    byte ptr [0xaff31], 0
07A4AD  mov    dword ptr [ebx + 0x34], esi
07A4B0  mov    dword ptr [ebx + 0x30], esi
07A4B3  mov    dword ptr [ebx + 0x40], esi
07A4B6  mov    dword ptr [ebx + 0x2c], esi
07A4B9  mov    dword ptr [ebx + 0x48], 0x100
07A4C0  mov    dword ptr [ebx + 0x3c], esi
07A4C3  mov    dword ptr [ebx + 0x38], esi
07A4C6  mov    dword ptr [esp], edi
07A4C9  mov    dword ptr [esp + 4], 0x4f4d5441
07A4D1  mov    dword ptr [esp + 8], esi
07A4D5  call   0x90874
07A4DA  test   eax, eax
07A4DC  je     0x7a4ec
07A4DE  mov    dword ptr [esp], edi
07A4E1  call   0x8efc8
07A4E6  mov    dword ptr [ebx + 0x44], eax
07A4E9  jmp    0x7a4f8
07A4EB  nop    
07A4EC  mov    dword ptr [esp], 0xa002
07A4F3  call   0x94fc4
07A4F8  test   dword ptr [0xbee10], 0xfffffffe
07A502  jne    0x7a5ac
07A508  mov    dword ptr [ebp - 0x7c], esi
07A50B  mov    byte ptr [ebp - 0xf], 0
07A50F  mov    byte ptr [ebp - 0x29], 0
07A513  mov    byte ptr [ebp - 0x78], 0
07A517  mov    byte ptr [ebp - 0xc], 0
07A51B  lea    eax, [ebp - 0x7c]
07A51E  mov    dword ptr [esp], eax
07A521  mov    eax, 1
07A526  mov    dword ptr [esp + 4], 0xbb498
07A52E  mov    dword ptr [esp + 8], eax
07A532  mov    dword ptr [esp + 0xc], eax
07A536  call   0x8eab8
07A53B  mov    eax, dword ptr [ebp - 0x14]
07A53E  mov    dword ptr [ebp - 4], eax
07A541  mov    eax, dword ptr [0xbee10]
07A546  test   al, 1
07A548  je     0x7a554
07A54A  and    al, 0xfe
07A54C  mov    dword ptr [esp], eax
07A54F  call   0xa470e
07A554  lea    ecx, [0xbee10]
07A55A  mov    dword ptr [ecx], esi
07A55C  mov    eax, dword ptr [ebp - 4]
07A55F  mov    dword ptr [esp], eax
07A562  call   0xa4587
07A567  lea    ecx, [0xbee10]
07A56D  mov    dword ptr [ecx], eax
07A56F  test   eax, eax
07A571  je     0x7a577
07A573  or     al, 1
07A575  mov    dword ptr [ecx], eax
