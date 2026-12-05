076B40  push   ebp
076B41  mov    ebp, esp
076B43  sub    esp, 0x10
076B46  push   esi
076B47  mov    esi, dword ptr [ebp + 8]
076B4A  sub    esp, 8
076B4D  mov    cl, byte ptr [esi + 0xdc]
076B53  test   byte ptr [esi + 0x104], 4
076B5A  je     0x76b6c
076B5C  test   cl, cl
076B5E  jne    0x76b6c
076B60  mov    dword ptr [esi + 0x54], 0
076B67  jmp    0x76c10
076B6C  mov    eax, dword ptr [ebp + 0xc]
076B6F  mov    eax, dword ptr [eax + 0x44]
076B72  shl    eax, 8
076B75  mov    dword ptr [ebp - 4], eax
076B78  test   cl, cl
076B7A  je     0x76b90
076B7C  mov    eax, dword ptr [esi + 0xe4]
076B82  shl    eax, 8
076B85  mov    dword ptr [ebp - 8], eax
076B88  mov    dword ptr [ebp - 4], eax
076B8B  jmp    0x76b93
076B8D  nop    
076B8E  nop    
076B8F  nop    
076B90  mov    dword ptr [ebp - 8], eax
076B93  mov    ecx, dword ptr [ebp - 4]
076B96  mov    eax, ecx
076B98  sar    eax, 3
076B9B  shr    eax, 0x1c
076B9E  add    eax, ecx
076BA0  sar    eax, 4
076BA3  mov    dword ptr [ebp - 4], eax
076BA6  xor    eax, eax
076BA8  mov    al, byte ptr [esi + 0xa5]
076BAE  shl    eax, 8
076BB1  mov    dword ptr [ebp - 8], eax
076BB4  mov    dword ptr [esi + 0x54], eax
076BB7  mov    eax, dword ptr [esi + 0x54]
076BBA  mov    dword ptr [esp], eax
076BBD  mov    eax, dword ptr [0xbee1c]
076BC2  mov    dword ptr [esp + 4], eax
076BC6  call   0x15dab
076BCB  mov    dword ptr [esi + 0x54], eax
076BCE  mov    eax, dword ptr [esi + 0x54]
076BD1  mov    dword ptr [esp], eax
076BD4  mov    eax, dword ptr [ebp - 4]
076BD7  mov    dword ptr [esp + 4], eax
076BDB  call   0x15dab
076BE0  mov    dword ptr [esi + 0x54], eax
076BE3  mov    eax, dword ptr [0xbd9c0]
076BE8  cmp    dword ptr [esi], eax
076BEA  jne    0x76c10
076BEC  cmp    byte ptr [0xbfdd8], 0
076BF3  je     0x76c10
076BF5  mov    eax, dword ptr [esi + 0x30]
076BF8  mov    dword ptr [ebp - 0xc], eax
076BFB  mov    dword ptr [esp], eax
076BFE  mov    eax, dword ptr [esi + 0xc4]
076C04  mov    dword ptr [esp + 4], eax
076C08  call   0x15dab
076C0D  sub    dword ptr [esi + 0x54], eax
076C10  mov    esi, dword ptr [ebp - 0x14]
076C13  mov    esp, ebp
076C15  pop    ebp
076C16  ret    
