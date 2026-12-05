07621C  push   ebp
07621D  mov    ebp, esp
07621F  sub    esp, 0x30
076222  push   edi
076223  push   esi
076224  mov    esi, dword ptr [ebp + 8]
076227  push   ebx
076228  sub    esp, 8
07622B  mov    eax, dword ptr [esi + 0x98]
076231  mov    dword ptr [ebp - 4], eax
076234  mov    dword ptr [esp], esi
076237  call   0x75e38
07623C  mov    ecx, dword ptr [eax]
07623E  mov    dword ptr [ebp - 8], ecx
076241  cmp    ecx, 0x5a00
076247  jle    0x76254
076249  add    ecx, 0xffff4c00
07624F  jmp    0x76262
076251  nop    
076252  nop    
076253  nop    
076254  cmp    ecx, 0xffffa600
07625A  jge    0x76265
07625C  add    ecx, 0xb400
076262  mov    dword ptr [ebp - 8], ecx
076265  xor    eax, eax
076267  mov    al, byte ptr [esi + 0x84]
07626D  shl    eax, 8
076270  add    eax, 0x500
076275  cmp    ecx, eax
076277  jg     0x7627f
076279  neg    eax
07627B  cmp    ecx, eax
07627D  jge    0x76282
07627F  mov    dword ptr [ebp - 8], eax
076282  mov    dword ptr [esp], esi
076285  call   0x758d4
07628A  mov    eax, dword ptr [eax]
07628C  mov    dword ptr [ebp - 0xc], eax
07628F  cmp    eax, 0x5a00
076294  jle    0x762a0
076296  add    eax, 0xffff4c00
07629B  jmp    0x762ac
07629D  nop    
07629E  nop    
07629F  nop    
0762A0  cmp    eax, 0xffffa600
0762A5  jge    0x762af
0762A7  add    eax, 0xb400
0762AC  mov    dword ptr [ebp - 0xc], eax
0762AF  xor    ecx, ecx
0762B1  mov    cl, byte ptr [esi + 0x84]
0762B7  shl    ecx, 8
0762BA  add    ecx, 0x500
0762C0  cmp    eax, ecx
0762C2  jg     0x762ca
0762C4  neg    ecx
0762C6  cmp    eax, ecx
0762C8  jge    0x762cd
0762CA  mov    dword ptr [ebp - 0xc], ecx
0762CD  mov    dword ptr [esp], esi
0762D0  call   0x75930
0762D5  mov    eax, dword ptr [eax]
0762D7  mov    dword ptr [ebp - 0x10], eax
0762DA  mov    dword ptr [esp], esi
0762DD  call   0x75e30
0762E2  mov    eax, dword ptr [eax]
0762E4  mov    dword ptr [ebp - 0x14], eax
0762E7  mov    dword ptr [esp], esi
0762EA  call   0x75064
0762EF  mov    edi, eax
0762F1  mov    eax, dword ptr [esi + 0x98]
0762F7  mov    dword ptr [ebp - 0x18], eax
0762FA  mov    eax, dword ptr [esi + 0x98]
076300  mov    dword ptr [ebp - 0x1c], eax
076303  lea    ebx, [ebp - 0x1c]
076306  mov    eax, dword ptr [ebp - 8]
076309  mov    dword ptr [ebp - 0x24], eax
07630C  mov    eax, dword ptr [ebp - 0x24]
07630F  test   eax, eax
076311  jge    0x76318
076313  neg    eax
076315  mov    dword ptr [ebp - 0x24], eax
076318  mov    dword ptr [ebp - 0x20], eax
07631B  mov    eax, dword ptr [ebx]
07631D  mov    dword ptr [esp], eax
076320  mov    eax, dword ptr [ebp - 0x20]
076323  mov    dword ptr [esp + 4], eax
076327  call   0x15dab
07632C  mov    dword ptr [ebx], eax
07632E  mov    eax, dword ptr [ebp - 0x1c]
076331  sar    eax, 1
076333  mov    dword ptr [ebp - 0x1c], eax
076336  add    dword ptr [ebp - 0x18], eax
076339  mov    eax, dword ptr [esi + 0x98]
07633F  mov    dword ptr [ebp - 0x24], eax
076342  mov    eax, dword ptr [ebp - 0x24]
076345  lea    ebx, [ebp - 0x24]
076348  mov    dword ptr [esp], eax
07634B  mov    eax, dword ptr [ebp - 8]
07634E  mov    dword ptr [esp + 4], eax
076352  call   0x15dab
076357  mov    dword ptr [ebp - 0x24], eax
07635A  mov    dword ptr [esp], eax
07635D  mov    eax, dword ptr [ebp - 8]
076360  mov    dword ptr [esp + 4], eax
076364  call   0x15dab
076369  sar    eax, 4
07636C  add    dword ptr [ebp - 0x18], eax
07636F  mov    eax, dword ptr [ebp - 4]
076372  mov    dword ptr [ebp - 0x24], eax
076375  mov    dword ptr [ebp - 0x1c], eax
076378  mov    eax, dword ptr [ebp - 0xc]
07637B  mov    dword ptr [ebp - 0x2c], eax
07637E  mov    eax, dword ptr [ebp - 0x2c]
076381  test   eax, eax
076383  jge    0x7638a
076385  neg    eax
076387  mov    dword ptr [ebp - 0x2c], eax
07638A  mov    dword ptr [ebp - 0x28], eax
07638D  mov    eax, dword ptr [ebx]
07638F  mov    dword ptr [esp], eax
076392  mov    eax, dword ptr [ebp - 0x28]
076395  mov    dword ptr [esp + 4], eax
076399  call   0x15dab
07639E  mov    dword ptr [ebx], eax
0763A0  mov    eax, dword ptr [ebp - 0x24]
0763A3  sar    eax, 1
0763A5  add    dword ptr [ebp - 0x1c], eax
0763A8  mov    eax, dword ptr [ebp - 4]
0763AB  mov    dword ptr [ebp - 0x24], eax
0763AE  mov    dword ptr [esp], eax
0763B1  mov    eax, dword ptr [ebp - 0xc]
0763B4  mov    dword ptr [esp + 4], eax
0763B8  call   0x15dab
0763BD  mov    dword ptr [ebp - 0x24], eax
0763C0  mov    dword ptr [esp], eax
0763C3  mov    eax, dword ptr [ebp - 0xc]
0763C6  mov    dword ptr [esp + 4], eax
0763CA  call   0x15dab
0763CF  sar    eax, 4
0763D2  mov    dword ptr [ebp - 0x24], eax
0763D5  add    eax, dword ptr [ebp - 0x1c]
0763D8  mov    dword ptr [ebp - 0x1c], eax
0763DB  sar    eax, 3
0763DE  mov    dword ptr [ebp - 0x30], eax
0763E1  mov    dword ptr [ebp - 0x2c], eax
0763E4  mov    eax, dword ptr [ebp - 0x2c]
0763E7  add    eax, dword ptr [ebp - 0x18]
0763EA  add    eax, dword ptr [ebp - 0x14]
0763ED  mov    dword ptr [ebp - 0x18], eax
0763F0  mov    dword ptr [esp], eax
0763F3  mov    eax, dword ptr [ebp - 0x10]
0763F6  mov    dword ptr [esp + 4], eax
0763FA  call   0x15dab
0763FF  mov    dword ptr [ebp - 0x18], eax
076402  cmp    byte ptr [esi + 0x20], 0
076406  je     0x7644f
076408  mov    eax, dword ptr [esi + 0x7c]
07640B  shl    eax, 8
07640E  mov    dword ptr [ebp - 0x30], eax
076411  mov    eax, dword ptr [ebp - 0x30]
076414  cmp    byte ptr [esi + 0x68], 5
076418  jle    0x76420
07641A  sar    eax, 1
07641C  jmp    0x76423
07641E  nop    
07641F  nop    
076420  shl    eax, 2
076423  mov    dword ptr [ebp - 0x30], eax
076426  mov    eax, dword ptr [edi + 4]
076429  cmp    eax, 0x100
07642E  jge    0x76449
076430  test   eax, eax
076432  jl     0x76449
076434  mov    eax, dword ptr [ebp - 0x30]
076437  mov    dword ptr [esp], eax
07643A  mov    eax, dword ptr [edi + 4]
07643D  mov    dword ptr [esp + 4], eax
076441  call   0x15dab
076446  mov    dword ptr [ebp - 0x30], eax
076449  mov    eax, dword ptr [ebp - 0x30]
07644C  add    dword ptr [ebp - 0x18], eax
07644F  mov    eax, dword ptr [edi]
076451  neg    eax
076453  mov    dword ptr [esi + 0x38], eax
076456  mov    eax, dword ptr [edi + 4]
076459  neg    eax
07645B  mov    dword ptr [esi + 0x3c], eax
07645E  mov    eax, dword ptr [edi + 8]
076461  neg    eax
076463  mov    dword ptr [esi + 0x40], eax
076466  add    esi, 0x38
076469  mov    dword ptr [esp], esi
07646C  call   0x16e94
076471  mov    eax, dword ptr [ebp - 0x18]
076474  mov    dword ptr [ebp - 0x30], eax
076477  mov    eax, dword ptr [esi]
076479  mov    dword ptr [esp], eax
07647C  mov    edi, dword ptr [ebp - 0x30]
07647F  mov    dword ptr [esp + 4], edi
076483  call   0x15dab
076488  mov    dword ptr [esi], eax
07648A  mov    eax, dword ptr [esi + 4]
07648D  mov    dword ptr [esp], eax
076490  mov    dword ptr [esp + 4], edi
076494  call   0x15dab
076499  mov    dword ptr [esi + 4], eax
07649C  mov    eax, dword ptr [esi + 8]
07649F  mov    dword ptr [esp], eax
0764A2  mov    dword ptr [esp + 4], edi
0764A6  call   0x15dab
0764AB  mov    dword ptr [esi + 8], eax
0764AE  mov    eax, esi
0764B0  mov    ebx, dword ptr [ebp - 0x3c]
0764B3  mov    esi, dword ptr [ebp - 0x38]
0764B6  mov    edi, dword ptr [ebp - 0x34]
0764B9  mov    esp, ebp
0764BB  pop    ebp
0764BC  ret    
