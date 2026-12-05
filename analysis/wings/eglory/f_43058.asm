043058  push   ebp
043059  mov    ebp, esp
04305B  sub    esp, 0x9c
043061  push   edi
043062  push   esi
043063  push   ebx
043064  mov    ebx, dword ptr [ebp + 8]
043067  sub    esp, 0x1c
04306A  mov    eax, dword ptr [ebx + 0x40]
04306D  mov    dword ptr [ebp - 0x28], eax
043070  mov    eax, dword ptr [ebx + 0x44]
043073  mov    dword ptr [ebp - 0x2c], eax
043076  mov    eax, dword ptr [ebx + 0x48]
043079  mov    dword ptr [ebp - 0x30], eax
04307C  cmp    word ptr [0xaeaec], 0
043084  jne    0x43096
043086  mov    dword ptr [esp], ebx
043089  mov    dword ptr [esp + 4], 0x800
043091  call   0x43ea4
043096  mov    eax, dword ptr [0xbd9c0]
04309B  cmp    dword ptr [ebx + 0x14], eax
04309E  jne    0x43339
0430A4  cmp    dword ptr [0xbfeb4], 0x11
0430AB  jne    0x43339
0430B1  mov    eax, dword ptr [0xbfeb8]
0430B6  test   al, 0x30
0430B8  jne    0x43339
0430BE  test   al, 0xc0
0430C0  jne    0x43339
0430C6  test   al, 0xc
0430C8  jne    0x43220
0430CE  mov    eax, dword ptr [ebx + 0x2c]
0430D1  mov    eax, dword ptr [eax]
0430D3  test   eax, eax
0430D5  je     0x430e0
0430D7  mov    di, word ptr [eax + 0x76]
0430DB  jmp    0x430e2
0430DD  nop    
0430DE  nop    
0430DF  nop    
0430E0  sub    edi, edi
0430E2  mov    dword ptr [esp], ebx
0430E5  mov    dword ptr [esp + 4], edi
0430E9  call   0x42804
0430EE  mov    esi, eax
0430F0  cmp    di, 0x800
0430F5  jne    0x43148
0430F7  mov    eax, dword ptr [0xaeb64]
0430FC  mov    dword ptr [esp], eax
0430FF  call   0x138d4
043104  sub    ecx, ecx
043106  mov    edx, dword ptr [0xb7ff0]
04310C  cmp    dword ptr [eax], edx
04310E  jne    0x4311d
043110  mov    edx, dword ptr [0xb7ff4]
043116  cmp    dword ptr [eax + 4], edx
043119  jne    0x4311d
04311B  mov    cl, 1
04311D  xor    eax, eax
04311F  lea    edi, [ebp - 0x94]
043125  mov    al, cl
043127  test   al, al
043129  je     0x43138
04312B  mov    dword ptr [esp], edi
04312E  mov    dword ptr [esp + 4], 0xb7ff8
043136  jmp    0x43159
043138  mov    dword ptr [esp], edi
04313B  mov    dword ptr [esp + 4], 0xb8004
043143  jmp    0x43159
043145  nop    
043146  nop    
043147  nop    
043148  lea    edi, [ebp - 0x94]
04314E  mov    dword ptr [esp], edi
043151  mov    dword ptr [esp + 4], 0xb8010
043159  call   0xa6294
04315E  mov    eax, edi
043160  lea    edi, [ebp - 0x74]
043163  cmp    byte ptr [0xbcc63], 0
04316A  je     0x4317c
04316C  mov    dword ptr [esp], edi
04316F  mov    dword ptr [esp + 4], 0xb801c
043177  jmp    0x431eb
043179  nop    
04317A  nop    
04317B  nop    
04317C  mov    ecx, dword ptr [esi + 0x18]
04317F  cmp    ecx, 0xa
043182  jg     0x431a0
043184  mov    dword ptr [esp], edi
043187  mov    dword ptr [esp + 4], 0xb8034
04318F  mov    dword ptr [esp + 8], ecx
043193  mov    dword ptr [esp + 0xc], eax
043197  call   0xa6294
04319C  jmp    0x431f4
04319E  nop    
04319F  nop    
0431A0  cmp    ecx, 0x32
0431A3  jg     0x431b4
0431A5  mov    dword ptr [esp], edi
0431A8  mov    dword ptr [esp + 4], 0xb8044
0431B0  jmp    0x431eb
0431B2  nop    
0431B3  nop    
0431B4  cmp    ecx, 0x7d
0431B7  jg     0x431c8
0431B9  mov    dword ptr [esp], edi
0431BC  mov    dword ptr [esp + 4], 0xb805c
0431C4  jmp    0x431eb
0431C6  nop    
0431C7  nop    
0431C8  cmp    ecx, 0xfa
0431CE  jge    0x431e0
0431D0  mov    dword ptr [esp], edi
0431D3  mov    dword ptr [esp + 4], 0xb8078
0431DB  jmp    0x431eb
0431DD  nop    
0431DE  nop    
0431DF  nop    
0431E0  mov    dword ptr [esp], edi
0431E3  mov    dword ptr [esp + 4], 0xb8094
0431EB  mov    dword ptr [esp + 8], eax
0431EF  call   0xa6294
0431F4  mov    dword ptr [ebp - 0x98], 0x200
0431FE  mov    dword ptr [esp], 0xbce38
043205  mov    dword ptr [esp + 4], edi
043209  mov    eax, dword ptr [ebp - 0x98]
04320F  mov    dword ptr [esp + 8], eax
043213  call   0x58850
043218  jmp    0x43339
04321D  nop    
04321E  nop    
04321F  nop    
043220  mov    al, byte ptr [0xaeba0]
043225  test   al, al
043227  je     0x43339
04322D  mov    ecx, dword ptr [ebx + 0x2c]
043230  mov    ecx, dword ptr [ecx]
043232  test   ecx, ecx
043234  je     0x4323c
043236  mov    si, word ptr [ecx + 0x76]
04323A  jmp    0x4323e
04323C  sub    esi, esi
04323E  cmp    al, 1
043240  jne    0x432b5
043242  mov    dword ptr [esp], ebx
043245  mov    dword ptr [esp + 4], 0x20
04324D  call   0x43ea4
043252  test   al, al
043254  je     0x432b0
043256  lea    edi, [ebp - 0x54]
043259  cmp    byte ptr [0xbcc63], 0
043260  je     0x43274
043262  mov    dword ptr [esp], edi
043265  mov    dword ptr [esp + 4], 0xb80a8
04326D  call   0xa6294
043272  jmp    0x43297
043274  mov    dword ptr [esp], ebx
043277  mov    eax, dword ptr [ebx + 0x2c]
04327A  mov    dword ptr [esp + 4], eax
04327E  call   0x43e24
043283  mov    dword ptr [esp], edi
043286  mov    dword ptr [esp + 4], 0xb80b8
04328E  mov    dword ptr [esp + 8], eax
043292  call   0xa6294
043297  mov    dword ptr [ebp - 0x58], 0x200
04329E  mov    dword ptr [esp], 0xbce38
0432A5  mov    dword ptr [esp + 4], edi
0432A9  mov    eax, dword ptr [ebp - 0x58]
0432AC  jmp    0x43324
0432AE  nop    
0432AF  nop    
0432B0  mov    al, byte ptr [0xaeba0]
0432B5  cmp    al, 2
0432B7  jne    0x4332d
0432B9  mov    dword ptr [esp], ebx
0432BC  mov    dword ptr [esp + 4], 0x1000
0432C4  call   0x43ea4
0432C9  test   al, al
0432CB  je     0x4332d
0432CD  lea    edi, [ebp - 0x54]
0432D0  cmp    byte ptr [0xbcc63], 0
0432D7  je     0x432ec
0432D9  mov    dword ptr [esp], edi
0432DC  mov    dword ptr [esp + 4], 0xb80c4
0432E4  call   0xa6294
0432E9  jmp    0x4330f
0432EB  nop    
0432EC  mov    dword ptr [esp], ebx
0432EF  mov    eax, dword ptr [ebx + 0x2c]
0432F2  mov    dword ptr [esp + 4], eax
0432F6  call   0x43e24
0432FB  mov    dword ptr [esp], edi
0432FE  mov    dword ptr [esp + 4], 0xb80d8
043306  mov    dword ptr [esp + 8], eax
04330A  call   0xa6294
04330F  mov    dword ptr [ebp - 0x58], 0x200
043316  mov    dword ptr [esp], 0xbce38
04331D  mov    dword ptr [esp + 4], edi
043321  mov    eax, dword ptr [ebp - 0x58]
043324  mov    dword ptr [esp + 8], eax
043328  call   0x58850
04332D  mov    dword ptr [esp], ebx
043330  mov    dword ptr [esp + 4], esi
043334  call   0x43ea4
043339  cmp    dword ptr [ebx + 0x50], 0
04333D  je     0x43dec
043343  mov    edx, dword ptr [ebx + 0x28]
043346  test   edx, edx
043348  je     0x43dec
04334E  mov    ecx, dword ptr [ebx]
043350  mov    eax, ecx
043352  shl    eax, 3
043355  sub    eax, ecx
043357  lea    eax, [edx + eax*4]
04335A  mov    dword ptr [ebx + 0x2c], eax
04335D  mov    ecx, dword ptr [ebp - 0x30]
043360  sub    ecx, dword ptr [0xaeae0]
043366  mov    dword ptr [ebp - 0x30], ecx
043369  cmp    dword ptr [ebp - 0x30], 0
04336D  jge    0x43377
04336F  sub    ecx, ecx
043371  mov    dword ptr [ebp - 0x34], ecx
043374  mov    dword ptr [ebp - 0x30], ecx
043377  mov    ecx, dword ptr [ebp - 0x2c]
04337A  sub    ecx, dword ptr [0xaeae0]
043380  mov    dword ptr [ebp - 0x2c], ecx
043383  cmp    dword ptr [ebp - 0x2c], 0
043387  jge    0x43391
043389  sub    ecx, ecx
04338B  mov    dword ptr [ebp - 0x38], ecx
04338E  mov    dword ptr [ebp - 0x2c], ecx
043391  mov    ecx, dword ptr [ebp - 0x28]
043394  sub    ecx, dword ptr [0xaeae0]
04339A  mov    dword ptr [ebp - 0x28], ecx
04339D  cmp    dword ptr [ebp - 0x28], 0
0433A1  jge    0x433ab
0433A3  sub    ecx, ecx
0433A5  mov    dword ptr [ebp - 0x3c], ecx
0433A8  mov    dword ptr [ebp - 0x28], ecx
0433AB  mov    edi, dword ptr [ebp + 0xc]
0433AE  test   edi, edi
0433B0  je     0x43dec
0433B6  cmp    byte ptr [edi + 0x20], 0
0433BA  je     0x43480
0433C0  mov    ecx, 0x20
0433C5  mov    eax, dword ptr [eax]
0433C7  test   eax, eax
0433C9  je     0x433d4
0433CB  mov    ax, word ptr [eax + 0x76]
0433CF  mov    dword ptr [ebp - 0x10], eax
0433D2  jmp    0x433db
0433D4  mov    dword ptr [ebp - 0x10], 0
0433DB  mov    dword ptr [esp], ebx
0433DE  mov    dword ptr [esp + 4], ecx
0433E2  call   0x43ea4
0433E7  test   al, al
0433E9  je     0x43464
0433EB  mov    dword ptr [esp], ebx
0433EE  mov    eax, dword ptr [ebx + 0x2c]
0433F1  mov    dword ptr [esp + 4], eax
0433F5  call   0x43e24
0433FA  test   eax, eax
0433FC  jne    0x43411
0433FE  cmp    byte ptr [0xbcc63], 0
043405  je     0x43464
043407  mov    eax, dword ptr [0xbd9c0]
04340C  cmp    dword ptr [ebx + 0x14], eax
04340F  jne    0x43464
043411  mov    eax, dword ptr [ebx + 0x2c]
043414  mov    eax, dword ptr [eax]
043416  test   eax, eax
043418  je     0x43420
04341A  mov    ax, word ptr [eax + 0x76]
04341E  jmp    0x43422
043420  sub    eax, eax
043422  mov    dword ptr [esp], ebx
043425  mov    dword ptr [esp + 4], eax
043429  call   0x42804
04342E  lea    esi, [ebx + 0x44]
043431  test   eax, eax
043433  je     0x43467
043435  mov    ecx, dword ptr [ebx + 0x2c]
043438  mov    dword ptr [esp], ecx
04343B  mov    ecx, dword ptr [ebx + 0x14]
04343E  mov    dword ptr [esp + 4], ecx
043442  mov    dword ptr [esp + 8], 0
04344A  mov    dword ptr [esp + 0xc], eax
04344E  mov    dword ptr [esp + 0x10], ebx
043452  call   0x429c0
043457  test   al, al
043459  je     0x43467
04345B  mov    eax, dword ptr [esi]
04345D  mov    dword ptr [ebp - 0x2c], eax
043460  jmp    0x43467
043462  nop    
043463  nop    
043464  lea    esi, [ebx + 0x44]
043467  mov    dword ptr [esp], ebx
04346A  mov    eax, dword ptr [ebp - 0x10]
04346D  mov    dword ptr [esp + 4], eax
043471  call   0x43ea4
043476  mov    dword ptr [ebp - 0x24], esi
043479  mov    eax, dword ptr [ebx + 0x2c]
04347C  jmp    0x43486
04347E  nop    
04347F  nop    
043480  lea    ecx, [ebx + 0x44]
043483  mov    dword ptr [ebp - 0x24], ecx
043486  cmp    byte ptr [edi + 0x21], 0
04348A  je     0x43550
043490  mov    ecx, 0x1000
043495  mov    eax, dword ptr [eax]
043497  test   eax, eax
043499  je     0x434a4
04349B  mov    ax, word ptr [eax + 0x76]
04349F  mov    dword ptr [ebp - 0xc], eax
0434A2  jmp    0x434ab
0434A4  mov    dword ptr [ebp - 0xc], 0
0434AB  mov    dword ptr [esp], ebx
0434AE  mov    dword ptr [esp + 4], ecx
0434B2  call   0x43ea4
0434B7  test   al, al
0434B9  je     0x43534
0434BB  mov    dword ptr [esp], ebx
0434BE  mov    eax, dword ptr [ebx + 0x2c]
0434C1  mov    dword ptr [esp + 4], eax
0434C5  call   0x43e24
0434CA  test   eax, eax
0434CC  jne    0x434e1
0434CE  cmp    byte ptr [0xbcc63], 0
0434D5  je     0x43534
0434D7  mov    eax, dword ptr [0xbd9c0]
0434DC  cmp    dword ptr [ebx + 0x14], eax
0434DF  jne    0x43534
0434E1  mov    eax, dword ptr [ebx + 0x2c]
0434E4  mov    eax, dword ptr [eax]
0434E6  test   eax, eax
0434E8  je     0x434f0
0434EA  mov    ax, word ptr [eax + 0x76]
0434EE  jmp    0x434f2
0434F0  sub    eax, eax
0434F2  mov    dword ptr [esp], ebx
0434F5  mov    dword ptr [esp + 4], eax
0434F9  call   0x42804
0434FE  lea    esi, [ebx + 0x40]
043501  test   eax, eax
043503  je     0x43537
043505  mov    ecx, dword ptr [ebx + 0x2c]
043508  mov    dword ptr [esp], ecx
04350B  mov    ecx, dword ptr [ebx + 0x14]
04350E  mov    dword ptr [esp + 4], ecx
043512  mov    dword ptr [esp + 8], 0
04351A  mov    dword ptr [esp + 0xc], eax
04351E  mov    dword ptr [esp + 0x10], ebx
043522  call   0x429c0
043527  test   al, al
043529  je     0x43537
04352B  mov    eax, dword ptr [esi]
04352D  mov    dword ptr [ebp - 0x28], eax
043530  jmp    0x43537
043532  nop    
043533  nop    
043534  lea    esi, [ebx + 0x40]
043537  mov    dword ptr [esp], ebx
04353A  mov    eax, dword ptr [ebp - 0xc]
04353D  mov    dword ptr [esp + 4], eax
043541  call   0x43ea4
043546  mov    dword ptr [ebp - 0x20], esi
043549  mov    ecx, dword ptr [ebx + 0x2c]
04354C  jmp    0x43558
04354E  nop    
04354F  nop    
043550  lea    ecx, [ebx + 0x40]
043553  mov    dword ptr [ebp - 0x20], ecx
043556  mov    ecx, eax
043558  cmp    byte ptr [edi + 0x23], 0
04355C  je     0x435ee
043562  mov    eax, dword ptr [ecx]
043564  test   eax, eax
043566  je     0x43570
043568  mov    ax, word ptr [eax + 0x76]
04356C  jmp    0x43572
04356E  nop    
04356F  nop    
043570  sub    eax, eax
043572  cmp    ax, 0x800
043576  jne    0x435b4
043578  mov    dword ptr [esp], ebx
04357B  mov    dword ptr [esp + 4], 0x2000
043583  call   0x43ea4
043588  test   al, al
04358A  je     0x4359f
04358C  mov    dword ptr [esp], ebx
04358F  mov    eax, dword ptr [ebx + 0x2c]
043592  mov    dword ptr [esp + 4], eax
043596  call   0x43e24
04359B  test   eax, eax
04359D  jne    0x435eb
04359F  mov    dword ptr [esp], ebx
0435A2  mov    dword ptr [esp + 4], 0x800
0435AA  call   0x43ea4
0435AF  jmp    0x435eb
0435B1  nop    
0435B2  nop    
0435B3  nop    
0435B4  mov    dword ptr [esp], ebx
0435B7  mov    dword ptr [esp + 4], 0x800
0435BF  call   0x43ea4
0435C4  test   al, al
0435C6  je     0x435db
0435C8  mov    dword ptr [esp], ebx
0435CB  mov    eax, dword ptr [ebx + 0x2c]
0435CE  mov    dword ptr [esp + 4], eax
0435D2  call   0x43e24
0435D7  test   eax, eax
0435D9  jne    0x435eb
0435DB  mov    dword ptr [esp], ebx
0435DE  mov    dword ptr [esp + 4], 0x2000
0435E6  call   0x43ea4
0435EB  mov    ecx, dword ptr [ebx + 0x2c]
0435EE  mov    eax, dword ptr [ecx]
0435F0  test   eax, eax
0435F2  je     0x435fc
0435F4  mov    si, word ptr [eax + 0x76]
0435F8  jmp    0x435fe
0435FA  nop    
0435FB  nop    
0435FC  sub    esi, esi
0435FE  cmp    si, 0x800
043603  jne    0x43610
043605  mov    al, byte ptr [ebx + 0x98]
04360B  jmp    0x43616
04360D  nop    
04360E  nop    
04360F  nop    
043610  mov    al, byte ptr [ebx + 0x99]
043616  cmp    byte ptr [edi + 0x22], 0
04361A  je     0x43958
043620  test   al, al
043622  jne    0x43958
043628  mov    dword ptr [esp], ebx
04362B  mov    dword ptr [esp + 4], ecx
04362F  call   0x43e24
043634  test   eax, eax
043636  jne    0x43653
043638  cmp    byte ptr [0xbcc63], 0
04363F  je     0x43958
043645  mov    eax, dword ptr [0xbd9c0]
04364A  cmp    dword ptr [ebx + 0x14], eax
04364D  jne    0x43958
043653  mov    dword ptr [esp], ebx
043656  mov    dword ptr [esp + 4], esi
04365A  call   0x42804
04365F  mov    dword ptr [ebp - 0x18], eax
043662  lea    eax, [ebx + 0x48]
043665  mov    dword ptr [ebp - 0x1c], eax
043668  cmp    dword ptr [ebp - 0x18], 0
04366C  je     0x43933
043672  mov    eax, dword ptr [ebx + 0x2c]
043675  mov    dword ptr [esp], eax
043678  mov    eax, dword ptr [ebx + 0x14]
04367B  mov    dword ptr [esp + 4], eax
04367F  mov    dword ptr [esp + 8], 0
043687  mov    eax, dword ptr [ebp - 0x18]
04368A  mov    dword ptr [esp + 0xc], eax
04368E  mov    dword ptr [esp + 0x10], ebx
043692  call   0x429c0
043697  test   al, al
043699  je     0x43933
04369F  mov    eax, dword ptr [ebp - 0x1c]
0436A2  mov    eax, dword ptr [eax]
0436A4  mov    dword ptr [ebp - 0x30], eax
0436A7  test   si, 0x2800
0436AC  je     0x43845
0436B2  mov    eax, dword ptr [ebx + 0x14]
0436B5  cmp    byte ptr [eax + 0x64], 0xff
0436B9  jne    0x43754
0436BF  cmp    dword ptr [ebx + 0x30], 1
0436C3  jne    0x4370c
0436C5  mov    ecx, dword ptr [eax + 0x18]
0436C8  mov    dword ptr [ebp - 0x5c], ecx
0436CB  mov    ecx, dword ptr [eax + 0x1c]
0436CE  mov    dword ptr [ebp - 0x58], ecx
0436D1  mov    ecx, dword ptr [eax + 0x20]
0436D4  mov    dword ptr [ebp - 0x54], ecx
0436D7  lea    ecx, [ebp - 0x4c]
0436DA  mov    dword ptr [esp], ecx
0436DD  mov    dword ptr [esp + 4], eax
0436E1  mov    eax, dword ptr [eax + 0xc]
0436E4  call   dword ptr [eax + 0x4c]
0436E7  lea    eax, [ebp - 0x6c]
0436EA  mov    edx, dword ptr [ebp - 0x4c]
0436ED  mov    dword ptr [ebp - 0x6c], edx
0436F0  mov    edx, dword ptr [ebp - 0x48]
0436F3  mov    dword ptr [ebp - 0x68], edx
0436F6  mov    edx, dword ptr [ebp - 0x44]
0436F9  mov    dword ptr [ebp - 0x64], edx
0436FC  mov    dword ptr [esp], 4
043703  lea    ecx, [ebp - 0x5c]
043706  jmp    0x43831
04370B  nop    
04370C  mov    ecx, dword ptr [eax + 0x18]
04370F  mov    dword ptr [ebp - 0x5c], ecx
043712  mov    ecx, dword ptr [eax + 0x1c]
043715  mov    dword ptr [ebp - 0x58], ecx
043718  mov    ecx, dword ptr [eax + 0x20]
04371B  mov    dword ptr [ebp - 0x54], ecx
04371E  lea    ecx, [ebp - 0x4c]
043721  mov    dword ptr [esp], ecx
043724  mov    dword ptr [esp + 4], eax
043728  mov    eax, dword ptr [eax + 0xc]
04372B  call   dword ptr [eax + 0x4c]
04372E  lea    eax, [ebp - 0x6c]
043731  mov    edx, dword ptr [ebp - 0x4c]
043734  mov    dword ptr [ebp - 0x6c], edx
043737  mov    edx, dword ptr [ebp - 0x48]
04373A  mov    dword ptr [ebp - 0x68], edx
04373D  mov    edx, dword ptr [ebp - 0x44]
043740  mov    dword ptr [ebp - 0x64], edx
043743  mov    dword ptr [esp], 5
04374A  lea    ecx, [ebp - 0x5c]
04374D  jmp    0x43831
043752  nop    
043753  nop    
043754  cmp    si, 0x2000
043759  jne    0x437a4
04375B  mov    ecx, dword ptr [eax + 0x18]
04375E  mov    dword ptr [ebp - 0x5c], ecx
043761  mov    ecx, dword ptr [eax + 0x1c]
043764  mov    dword ptr [ebp - 0x58], ecx
043767  mov    ecx, dword ptr [eax + 0x20]
04376A  mov    dword ptr [ebp - 0x54], ecx
04376D  lea    ecx, [ebp - 0x4c]
043770  mov    dword ptr [esp], ecx
043773  mov    dword ptr [esp + 4], eax
043777  mov    eax, dword ptr [eax + 0xc]
04377A  call   dword ptr [eax + 0x4c]
04377D  lea    eax, [ebp - 0x6c]
043780  mov    edx, dword ptr [ebp - 0x4c]
043783  mov    dword ptr [ebp - 0x6c], edx
043786  mov    edx, dword ptr [ebp - 0x48]
043789  mov    dword ptr [ebp - 0x68], edx
04378C  mov    edx, dword ptr [ebp - 0x44]
04378F  mov    dword ptr [ebp - 0x64], edx
043792  mov    dword ptr [esp], 3
043799  lea    ecx, [ebp - 0x5c]
04379C  jmp    0x43831
0437A1  nop    
0437A2  nop    
0437A3  nop    
0437A4  cmp    dword ptr [ebx + 0x30], 1
0437A8  jne    0x437f0
0437AA  mov    ecx, dword ptr [eax + 0x18]
0437AD  mov    dword ptr [ebp - 0x5c], ecx
0437B0  mov    ecx, dword ptr [eax + 0x1c]
0437B3  mov    dword ptr [ebp - 0x58], ecx
0437B6  mov    ecx, dword ptr [eax + 0x20]
0437B9  mov    dword ptr [ebp - 0x54], ecx
0437BC  lea    ecx, [ebp - 0x4c]
0437BF  mov    dword ptr [esp], ecx
0437C2  mov    dword ptr [esp + 4], eax
0437C6  mov    eax, dword ptr [eax + 0xc]
0437C9  call   dword ptr [eax + 0x4c]
0437CC  lea    eax, [ebp - 0x6c]
0437CF  mov    edx, dword ptr [ebp - 0x4c]
0437D2  mov    dword ptr [ebp - 0x6c], edx
0437D5  mov    edx, dword ptr [ebp - 0x48]
0437D8  mov    dword ptr [ebp - 0x68], edx
0437DB  mov    edx, dword ptr [ebp - 0x44]
0437DE  mov    dword ptr [ebp - 0x64], edx
0437E1  mov    dword ptr [esp], 1
0437E8  lea    ecx, [ebp - 0x5c]
0437EB  jmp    0x43831
0437ED  nop    
0437EE  nop    
0437EF  nop    
0437F0  mov    ecx, dword ptr [eax + 0x18]
0437F3  mov    dword ptr [ebp - 0x5c], ecx
0437F6  mov    ecx, dword ptr [eax + 0x1c]
0437F9  mov    dword ptr [ebp - 0x58], ecx
0437FC  mov    ecx, dword ptr [eax + 0x20]
0437FF  mov    dword ptr [ebp - 0x54], ecx
043802  lea    ecx, [ebp - 0x4c]
043805  mov    dword ptr [esp], ecx
043808  mov    dword ptr [esp + 4], eax
04380C  mov    eax, dword ptr [eax + 0xc]
04380F  call   dword ptr [eax + 0x4c]
043812  lea    eax, [ebp - 0x6c]
043815  mov    edx, dword ptr [ebp - 0x4c]
043818  mov    dword ptr [ebp - 0x6c], edx
04381B  mov    edx, dword ptr [ebp - 0x48]
04381E  mov    dword ptr [ebp - 0x68], edx
043821  mov    edx, dword ptr [ebp - 0x44]
043824  mov    dword ptr [ebp - 0x64], edx
043827  mov    dword ptr [esp], 2
04382E  lea    ecx, [ebp - 0x5c]
043831  mov    dword ptr [esp + 4], ecx
043835  mov    dword ptr [esp + 8], eax
043839  mov    eax, dword ptr [ebx + 0x14]
04383C  mov    dword ptr [esp + 0xc], eax
043840  call   0x675e0
043845  cmp    byte ptr [0xbcc66], 0
04384C  je     0x43933
043852  mov    eax, dword ptr [0xbd9c0]
043857  cmp    dword ptr [ebx + 0x14], eax
04385A  jne    0x43933
043860  cmp    si, 0x800
043865  jne    0x438cc
043867  mov    eax, dword ptr [ebx + 0x90]
04386D  sar    eax, 8
043870  mov    dword ptr [esp], eax
043873  call   0x15ccc
043878  test   al, al
04387A  je     0x438a5
04387C  mov    byte ptr [ebx + 0x98], 1
043883  mov    dword ptr [ebp - 0x40], 0x200
04388A  mov    dword ptr [esp], 0xbce38
043891  mov    dword ptr [esp + 4], 0xb80e4
043899  mov    eax, dword ptr [ebp - 0x40]
04389C  mov    dword ptr [esp + 8], eax
0438A0  call   0x58850
0438A5  mov    ecx, dword ptr [ebx + 0x84]
0438AB  add    ecx, dword ptr [ebx + 0x90]
0438B1  mov    dword ptr [ebx + 0x90], ecx
0438B7  mov    eax, dword ptr [ebx + 0x8c]
0438BD  cmp    ecx, eax
0438BF  jle    0x43933
0438C1  mov    dword ptr [ebx + 0x90], eax
0438C7  jmp    0x43933
0438C9  nop    
0438CA  nop    
0438CB  nop    
0438CC  cmp    si, 0x2000
0438D1  jne    0x43933
0438D3  mov    eax, dword ptr [ebx + 0x94]
0438D9  sar    eax, 8
0438DC  mov    dword ptr [esp], eax
0438DF  call   0x15ccc
0438E4  test   al, al
0438E6  je     0x43911
0438E8  mov    byte ptr [ebx + 0x99], 1
0438EF  mov    dword ptr [ebp - 0x40], 0x200
0438F6  mov    dword ptr [esp], 0xbce38
0438FD  mov    dword ptr [esp + 4], 0xb80f0
043905  mov    eax, dword ptr [ebp - 0x40]
043908  mov    dword ptr [esp + 8], eax
04390C  call   0x58850
043911  mov    ecx, dword ptr [ebx + 0x84]
043917  add    ecx, dword ptr [ebx + 0x94]
04391D  mov    dword ptr [ebx + 0x94], ecx
043923  mov    eax, dword ptr [ebx + 0x8c]
043929  cmp    ecx, eax
04392B  jle    0x43933
04392D  mov    dword ptr [ebx + 0x94], eax
043933  cmp    dword ptr [ebp - 0x18], 0
043937  jne    0x43a0a
04393D  mov    eax, dword ptr [ebx + 0xc]
043940  mov    ecx, eax
043942  shl    ecx, 3
043945  sub    ecx, eax
043947  mov    eax, dword ptr [ebx + 0x28]
04394A  lea    eax, [eax + ecx*4]
04394D  mov    dword ptr [ebx + 0x2c], eax
043950  jmp    0x43a0a
043955  nop    
043956  nop    
043957  nop    
043958  mov    eax, dword ptr [ebx + 0x88]
04395E  mov    edx, dword ptr [ebx + 0x90]
043964  sub    edx, eax
043966  mov    dword ptr [ebx + 0x90], edx
04396C  mov    ecx, dword ptr [ebx + 0x94]
043972  sub    ecx, eax
043974  mov    dword ptr [ebx + 0x94], ecx
04397A  mov    eax, dword ptr [ebx + 0x80]
043980  cmp    edx, eax
043982  jge    0x439c8
043984  mov    dword ptr [ebx + 0x90], eax
04398A  cmp    byte ptr [ebx + 0x98], 0
043991  je     0x439c8
043993  mov    byte ptr [ebx + 0x98], 0
04399A  mov    dword ptr [ebp - 0x40], 0x200
0439A1  mov    dword ptr [esp], 0xbce38
0439A8  mov    dword ptr [esp + 4], 0xb8104
0439B0  mov    eax, dword ptr [ebp - 0x40]
0439B3  mov    dword ptr [esp + 8], eax
0439B7  call   0x58850
0439BC  mov    eax, dword ptr [ebx + 0x80]
0439C2  mov    ecx, dword ptr [ebx + 0x94]
0439C8  lea    esi, [ebx + 0x48]
0439CB  cmp    ecx, eax
0439CD  jge    0x43a07
0439CF  mov    dword ptr [ebx + 0x94], eax
0439D5  cmp    byte ptr [ebx + 0x99], 0
0439DC  je     0x43a07
0439DE  mov    byte ptr [ebx + 0x99], 0
0439E5  mov    dword ptr [ebp - 0x40], 0x200
0439EC  mov    dword ptr [esp], 0xbce38
0439F3  mov    dword ptr [esp + 4], 0xb8114
0439FB  mov    eax, dword ptr [ebp - 0x40]
0439FE  mov    dword ptr [esp + 8], eax
043A02  call   0x58850
043A07  mov    dword ptr [ebp - 0x1c], esi
043A0A  cmp    byte ptr [edi + 0x2a], 0
043A0E  je     0x43a23
043A10  lea    eax, [ebx + 0x1c]
043A13  mov    dword ptr [esp], eax
043A16  mov    dword ptr [esp + 4], 0
043A1E  call   0x4116c
043A23  mov    cl, byte ptr [edi + 0x29]
043A26  cmp    byte ptr [edi + 0x28], 0
043A2A  jne    0x43a34
043A2C  test   cl, cl
043A2E  je     0x43de1
043A34  mov    eax, dword ptr [ebx + 0x14]
043A37  lea    esi, [ebx + 0x1c]
043A3A  mov    dl, 1
043A3C  test   cl, cl
043A3E  je     0x43a4c
043A40  mov    dword ptr [ebp - 0x14], 0
043A47  jmp    0x43a4f
043A49  nop    
043A4A  nop    
043A4B  nop    
043A4C  mov    dword ptr [ebp - 0x14], edx
043A4F  cmp    eax, dword ptr [0xbd9c0]
043A55  je     0x43a84
043A57  mov    ecx, dword ptr [esi]
043A59  mov    dword ptr [esp], 0xbcdf8
043A60  mov    dword ptr [esp + 4], eax
043A64  mov    dword ptr [esp + 8], ecx
043A68  mov    eax, dword ptr [ebx + 0x60]
043A6B  mov    dword ptr [esp + 0xc], eax
043A6F  mov    dword ptr [esp + 0x10], 0xb4
043A77  mov    dword ptr [esp + 0x14], 1
043A7F  jmp    0x43af7
043A81  nop    
043A82  nop    
043A83  nop    
043A84  mov    edx, dword ptr [0xbfeb8]
043A8A  mov    cx, word ptr [0xbcc58]
043A91  cmp    cx, 4
043A95  je     0x43a9d
043A97  cmp    cx, 3
043A9B  jne    0x43aa4
043A9D  mov    cl, byte ptr [edi + 0x38]
043AA0  jmp    0x43aa6
043AA2  nop    
043AA3  nop    
043AA4  sub    ecx, ecx
043AA6  mov    edi, dword ptr [esi]
043AA8  test   dl, 0x30
043AAB  je     0x43b10
043AAD  test   cl, cl
043AAF  jne    0x43b10
043AB1  mov    edi, 2
043AB6  cmp    dword ptr [esi], 0
043AB9  je     0x43ad3
043ABB  mov    eax, dword ptr [esi]
043ABD  mov    dword ptr [esp], eax
043AC0  mov    eax, dword ptr [eax + 0xc]
043AC3  call   dword ptr [eax + 4]
043AC6  mov    ecx, dword ptr [ebx + 0x14]
043AC9  test   eax, eax
043ACB  je     0x43ad1
043ACD  cmp    byte ptr [eax + 0x1c], 2
043AD1  mov    eax, ecx
043AD3  mov    ecx, dword ptr [esi]
043AD5  mov    dword ptr [esp], 0xbcdf8
043ADC  mov    dword ptr [esp + 4], eax
043AE0  mov    dword ptr [esp + 8], ecx
043AE4  mov    eax, dword ptr [ebx + 0x60]
043AE7  mov    dword ptr [esp + 0xc], eax
043AEB  mov    dword ptr [esp + 0x10], 0xb4
043AF3  mov    dword ptr [esp + 0x14], edi
043AF7  mov    eax, dword ptr [ebp - 0x14]
043AFA  mov    dword ptr [esp + 0x18], eax
043AFE  call   0x2198c
043B03  mov    dword ptr [esp], esi
043B06  mov    dword ptr [esp + 4], eax
043B0A  jmp    0x43da0
043B0F  nop    
043B10  test   dl, 0xc0
043B13  je     0x43c68
043B19  test   cl, cl
043B1B  jne    0x43c68
043B21  cmp    dword ptr [esi], 0
043B24  je     0x43b42
043B26  mov    eax, dword ptr [esi]
043B28  mov    dword ptr [esp], eax
043B2B  mov    eax, dword ptr [eax + 0xc]
043B2E  call   dword ptr [eax + 4]
043B31  mov    ecx, dword ptr [ebx + 0x14]
043B34  test   eax, eax
043B36  je     0x43b40
043B38  cmp    byte ptr [eax + 0x1c], 1
043B3C  je     0x43b40
043B3E  sub    edi, edi
043B40  mov    eax, ecx
043B42  mov    ecx, dword ptr [esi]
043B44  mov    dword ptr [esp], 0xbcdf8
043B4B  mov    dword ptr [esp + 4], eax
043B4F  mov    dword ptr [esp + 8], ecx
043B53  mov    eax, dword ptr [ebx + 0x60]
043B56  mov    dword ptr [esp + 0xc], eax
043B5A  mov    dword ptr [esp + 0x10], 0xb4
043B62  mov    dword ptr [esp + 0x14], 1
043B6A  mov    eax, dword ptr [ebp - 0x14]
043B6D  mov    dword ptr [esp + 0x18], eax
043B71  call   0x2198c
043B76  mov    dword ptr [esp], esi
043B79  mov    dword ptr [esp + 4], eax
043B7D  call   0x4116c
043B82  mov    ecx, dword ptr [esi]
043B84  test   edi, edi
043B86  jne    0x43bd9
043B88  test   ecx, ecx
043B8A  je     0x43bd9
043B8C  cmp    byte ptr [ecx + 0x64], 0xff
043B90  jne    0x43bd9
043B92  mov    edi, dword ptr [esi]
043B94  mov    eax, dword ptr [esi]
043B96  mov    dword ptr [esp], 0xbcdf8
043B9D  mov    ecx, dword ptr [ebx + 0x14]
043BA0  mov    dword ptr [esp + 4], ecx
043BA4  mov    dword ptr [esp + 8], eax
043BA8  mov    eax, dword ptr [ebx + 0x60]
043BAB  mov    dword ptr [esp + 0xc], eax
043BAF  mov    dword ptr [esp + 0x10], 0xb4
043BB7  mov    dword ptr [esp + 0x14], 1
043BBF  mov    eax, dword ptr [ebp - 0x14]
043BC2  mov    dword ptr [esp + 0x18], eax
043BC6  call   0x2198c
043BCB  mov    dword ptr [esp], esi
043BCE  mov    dword ptr [esp + 4], eax
043BD2  call   0x4116c
043BD7  mov    ecx, dword ptr [esi]
043BD9  mov    eax, edi
043BDB  test   ecx, ecx
043BDD  je     0x43c44
043BDF  cmp    byte ptr [ecx + 0x64], 0xff
043BE3  jne    0x43c44
043BE5  cmp    eax, ecx
043BE7  je     0x43c44
043BE9  mov    edi, ebx
043BEB  mov    ebx, dword ptr [ebp - 0x14]
043BEE  mov    dword ptr [ebp - 8], eax
043BF1  mov    eax, dword ptr [esi]
043BF3  mov    dword ptr [esp], 0xbcdf8
043BFA  mov    ecx, dword ptr [edi + 0x14]
043BFD  mov    dword ptr [esp + 4], ecx
043C01  mov    dword ptr [esp + 8], eax
043C05  mov    eax, dword ptr [edi + 0x60]
043C08  mov    dword ptr [esp + 0xc], eax
043C0C  mov    dword ptr [esp + 0x10], 0xb4
043C14  mov    dword ptr [esp + 0x14], 1
043C1C  mov    dword ptr [esp + 0x18], ebx
043C20  call   0x2198c
043C25  mov    dword ptr [esp], esi
043C28  mov    dword ptr [esp + 4], eax
043C2C  call   0x4116c
043C31  mov    ecx, dword ptr [esi]
043C33  test   ecx, ecx
043C35  je     0x43c42
043C37  cmp    byte ptr [ecx + 0x64], 0xff
043C3B  jne    0x43c42
043C3D  cmp    dword ptr [ebp - 8], ecx
043C40  jne    0x43bf1
043C42  mov    ebx, edi
043C44  test   ecx, ecx
043C46  je     0x43da5
043C4C  cmp    byte ptr [ecx + 0x64], 0xff
043C50  jne    0x43da5
043C56  mov    dword ptr [esp], esi
043C59  mov    dword ptr [esp + 4], 0
043C61  jmp    0x43da0
043C66  nop    
043C67  nop    
043C68  cmp    dword ptr [esi], 0
043C6B  je     0x43c89
043C6D  mov    eax, dword ptr [esi]
043C6F  mov    dword ptr [esp], eax
043C72  mov    eax, dword ptr [eax + 0xc]
043C75  call   dword ptr [eax + 4]
043C78  mov    ecx, dword ptr [ebx + 0x14]
043C7B  test   eax, eax
043C7D  je     0x43c87
043C7F  cmp    byte ptr [eax + 0x1c], 1
043C83  je     0x43c87
043C85  sub    edi, edi
043C87  mov    eax, ecx
043C89  mov    ecx, dword ptr [esi]
043C8B  mov    dword ptr [esp], 0xbcdf8
043C92  mov    dword ptr [esp + 4], eax
043C96  mov    dword ptr [esp + 8], ecx
043C9A  mov    eax, dword ptr [ebx + 0x60]
043C9D  mov    dword ptr [esp + 0xc], eax
043CA1  mov    dword ptr [esp + 0x10], 0xb4
043CA9  mov    dword ptr [esp + 0x14], 1
043CB1  mov    eax, dword ptr [ebp - 0x14]
043CB4  mov    dword ptr [esp + 0x18], eax
043CB8  call   0x2198c
043CBD  mov    dword ptr [esp], esi
043CC0  mov    dword ptr [esp + 4], eax
043CC4  call   0x4116c
043CC9  mov    ecx, dword ptr [esi]
043CCB  test   edi, edi
043CCD  jne    0x43d20
043CCF  test   ecx, ecx
043CD1  je     0x43d20
043CD3  cmp    byte ptr [ecx + 0x64], 0xff
043CD7  je     0x43d20
043CD9  mov    edi, dword ptr [esi]
043CDB  mov    eax, dword ptr [esi]
043CDD  mov    dword ptr [esp], 0xbcdf8
043CE4  mov    ecx, dword ptr [ebx + 0x14]
043CE7  mov    dword ptr [esp + 4], ecx
043CEB  mov    dword ptr [esp + 8], eax
043CEF  mov    eax, dword ptr [ebx + 0x60]
043CF2  mov    dword ptr [esp + 0xc], eax
043CF6  mov    dword ptr [esp + 0x10], 0xb4
043CFE  mov    dword ptr [esp + 0x14], 1
043D06  mov    eax, dword ptr [ebp - 0x14]
043D09  mov    dword ptr [esp + 0x18], eax
043D0D  call   0x2198c
043D12  mov    dword ptr [esp], esi
043D15  mov    dword ptr [esp + 4], eax
043D19  call   0x4116c
043D1E  mov    ecx, dword ptr [esi]
043D20  mov    eax, edi
043D22  test   ecx, ecx
043D24  je     0x43d8b
043D26  cmp    byte ptr [ecx + 0x64], 0xff
043D2A  je     0x43d8b
043D2C  cmp    eax, ecx
043D2E  je     0x43d8b
043D30  mov    edi, ebx
043D32  mov    ebx, dword ptr [ebp - 0x14]
043D35  mov    dword ptr [ebp - 4], eax
043D38  mov    eax, dword ptr [esi]
043D3A  mov    dword ptr [esp], 0xbcdf8
043D41  mov    ecx, dword ptr [edi + 0x14]
043D44  mov    dword ptr [esp + 4], ecx
043D48  mov    dword ptr [esp + 8], eax
043D4C  mov    eax, dword ptr [edi + 0x60]
043D4F  mov    dword ptr [esp + 0xc], eax
043D53  mov    dword ptr [esp + 0x10], 0xb4
043D5B  mov    dword ptr [esp + 0x14], 1
043D63  mov    dword ptr [esp + 0x18], ebx
043D67  call   0x2198c
043D6C  mov    dword ptr [esp], esi
043D6F  mov    dword ptr [esp + 4], eax
043D73  call   0x4116c
043D78  mov    ecx, dword ptr [esi]
043D7A  test   ecx, ecx
043D7C  je     0x43d89
043D7E  cmp    byte ptr [ecx + 0x64], 0xff
043D82  je     0x43d89
043D84  cmp    dword ptr [ebp - 4], ecx
043D87  jne    0x43d38
043D89  mov    ebx, edi
043D8B  test   ecx, ecx
043D8D  je     0x43da5
043D8F  cmp    byte ptr [ecx + 0x64], 0xff
043D93  je     0x43da5
043D95  mov    dword ptr [esp], esi
043D98  mov    dword ptr [esp + 4], 0
043DA0  call   0x4116c
043DA5  mov    eax, dword ptr [0xbd9c0]
043DAA  cmp    dword ptr [ebx + 0x14], eax
043DAD  jne    0x43de1
043DAF  cmp    dword ptr [esi], 0
043DB2  je     0x43de1
043DB4  mov    eax, dword ptr [0xbce30]
043DB9  mov    dword ptr [esp], eax
043DBC  mov    eax, dword ptr [eax + 0x94]
043DC2  call   dword ptr [eax + 0x18]
043DC5  cmp    al, 0xa
043DC7  jne    0x43de1
043DC9  mov    byte ptr [0xaf6d8], 1
043DD0  mov    eax, dword ptr [0xbce30]
043DD5  mov    dword ptr [esp], eax
043DD8  mov    eax, dword ptr [eax + 0x94]
043DDE  call   dword ptr [eax + 4]
043DE1  mov    ebx, dword ptr [ebp - 0x1c]
043DE4  mov    eax, dword ptr [ebp - 0x20]
043DE7  mov    ecx, dword ptr [ebp - 0x24]
043DEA  jmp    0x43df5
043DEC  lea    ecx, [ebx + 0x44]
043DEF  lea    eax, [ebx + 0x40]
043DF2  add    ebx, 0x48
043DF5  mov    edx, dword ptr [ebp - 0x28]
043DF8  mov    dword ptr [eax], edx
043DFA  mov    eax, dword ptr [ebp - 0x2c]
043DFD  mov    dword ptr [ecx], eax
043DFF  mov    eax, dword ptr [ebp - 0x30]
043E02  mov    dword ptr [ebx], eax
043E04  mov    ebx, dword ptr [ebp - 0xa8]
043E0A  mov    esi, dword ptr [ebp - 0xa4]
043E10  mov    edi, dword ptr [ebp - 0xa0]
043E16  mov    esp, ebp
043E18  pop    ebp
043E19  ret    
043E1A  nop    
043E1B  nop    
043E1C  ret    
043E1D  nop    
043E1E  nop    
043E1F  nop    
043E20  ret    
043E21  nop    
043E22  nop    
043E23  nop    
043E24  push   edi
043E25  push   esi
043E26  push   ebx
043E27  sub    eax, eax
043E29  mov    edx, dword ptr [esp + 0x10]
043E2D  mov    edi, dword ptr [edx + 0x50]
043E30  test   edi, edi
043E32  je     0x43e66
043E34  mov    ecx, dword ptr [esp + 0x14]
043E38  mov    ecx, dword ptr [ecx]
043E3A  test   ecx, ecx
043E3C  je     0x43e44
043E3E  mov    cx, word ptr [ecx + 0x76]
043E42  jmp    0x43e46
043E44  sub    ecx, ecx
043E46  sub    esi, esi
043E48  mov    ebx, dword ptr [edx + 0x54]
043E4B  cmp    esi, ebx
043E4D  jge    0x43e66
043E4F  mov    edx, eax
043E51  mov    eax, ebx
043E53  cmp    word ptr [edi + 0x10], cx
043E57  jne    0x43e5c
043E59  add    edx, dword ptr [edi + 0x18]
043E5C  inc    esi
043E5D  add    edi, 0x30
043E60  cmp    esi, eax
043E62  jl     0x43e53
043E64  mov    eax, edx
043E66  pop    ebx
043E67  pop    esi
043E68  pop    edi
043E69  ret    
043E6A  nop    
043E6B  nop    
043E6C  push   esi
043E6D  mov    eax, dword ptr [esp + 8]
043E71  mov    esi, dword ptr [eax + 0x50]
043E74  test   esi, esi
043E76  je     0x43e9a
043E78  sub    edx, edx
043E7A  mov    eax, dword ptr [eax + 0x54]
043E7D  cmp    edx, eax
043E7F  jge    0x43e9a
043E81  mov    cx, word ptr [esp + 0xc]
043E86  cmp    word ptr [esi + 0x10], cx
043E8A  jne    0x43e92
043E8C  cmp    dword ptr [esi + 0x18], 0
043E90  jg     0x43ea0
043E92  inc    edx
043E93  add    esi, 0x30
043E96  cmp    edx, eax
043E98  jl     0x43e86
043E9A  sub    eax, eax
043E9C  jmp    0x43ea2
043E9E  nop    
043E9F  nop    
043EA0  mov    al, 1
043EA2  pop    esi
043EA3  ret    
