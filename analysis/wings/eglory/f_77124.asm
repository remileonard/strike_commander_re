077124  push   ebp
077125  mov    ebp, esp
077127  push   esi
077128  sub    esp, 8
07712B  mov    esi, dword ptr [ebp + 8]
07712E  mov    dword ptr [esp], esi
077131  mov    dword ptr [esp + 4], 0xa
077139  call   0x75c2c
07713E  mov    eax, dword ptr [eax]
077140  mov    dword ptr [esi + 0x58], eax
077143  mov    esi, dword ptr [ebp - 4]
077146  mov    esp, ebp
077148  pop    ebp
077149  ret    
07714A  nop    
07714B  nop    
07714C  push   ebp
07714D  mov    dword ptr [0xbee14], 0
077157  mov    ebp, esp
077159  sub    esp, 0x14
07715C  mov    dword ptr [0xbee18], 0
077166  mov    dword ptr [0xbee1c], 0x100
077170  mov    dword ptr [0xbee20], 0x100
07717A  push   edi
07717B  push   esi
07717C  push   ebx
07717D  sub    esp, 0xc
077180  mov    ebx, dword ptr [ebp + 8]
077183  mov    dword ptr [0xbee24], 0x100
07718D  mov    dword ptr [0xbee28], 0x100
077197  mov    dword ptr [0xbee2c], 0x100
0771A1  mov    dword ptr [0xbee30], 0x100
0771AB  mov    eax, dword ptr [ebx]
0771AD  mov    edi, dword ptr [eax + 0x7c]
0771B0  cmp    byte ptr [ebx + 0xdc], 0
0771B7  jne    0x77364
0771BD  mov    dword ptr [esp], edi
0771C0  lea    esi, [0xaffe4]
0771C6  mov    dword ptr [esp + 4], 0xaffe4
0771CE  call   0x3da60
0771D3  test   al, al
0771D5  je     0x77364
0771DB  cmp    byte ptr [0xb0008], 0
0771E2  je     0x771eb
0771E4  mov    byte ptr [0xb0008], 0
0771EB  cmp    word ptr [0xaeaec], 0
0771F3  jne    0x771ff
0771F5  mov    dword ptr [0xbeeb4], 0
0771FF  mov    dword ptr [esp], edi
077202  mov    dword ptr [esp + 4], esi
077206  call   0x3db6c
07720B  and    eax, 0xff
077210  shl    eax, 8
077213  mov    dword ptr [ebp - 4], eax
077216  mov    dword ptr [esp], edi
077219  mov    dword ptr [esp + 4], esi
07721D  call   0x3db10
077222  xor    ecx, ecx
077224  mov    cl, al
077226  mov    eax, dword ptr [0xbd9c0]
07722B  shl    ecx, 8
07722E  mov    dword ptr [ebp - 8], ecx
077231  cmp    dword ptr [ebx], eax
077233  jne    0x7726a
077235  cmp    ecx, dword ptr [0xbeeb4]
07723B  setg   al
07723E  shl    eax, 0x18
077241  sar    eax, 0x18
077244  test   al, al
077246  je     0x7726a
077248  mov    dword ptr [ebp - 0xc], 0x200
07724F  mov    dword ptr [esp], 0xbce38
077256  mov    dword ptr [esp + 4], 0xbb1a8
07725E  mov    eax, dword ptr [ebp - 0xc]
077261  mov    dword ptr [esp + 8], eax
077265  call   0x58850
07726A  mov    eax, dword ptr [ebp - 8]
07726D  mov    dword ptr [0xbeeb4], eax
077272  cmp    eax, dword ptr [ebp - 4]
077275  setge  al
077278  shl    eax, 0x18
07727B  sar    eax, 0x18
07727E  test   al, al
077280  je     0x77364
077286  mov    byte ptr [ebx + 0xdc], 1
07728D  mov    eax, dword ptr [ebx]
07728F  mov    dword ptr [esp], eax
077292  mov    dword ptr [esp + 4], 0
07729A  call   0x3eb64
07729F  mov    eax, dword ptr [0xbd9c0]
0772A4  cmp    dword ptr [ebx], eax
0772A6  jne    0x772ca
0772A8  mov    dword ptr [ebp - 0xc], 0x300
0772AF  mov    dword ptr [esp], 0xbce38
0772B6  mov    dword ptr [esp + 4], 0xbb1c0
0772BE  mov    eax, dword ptr [ebp - 0xc]
0772C1  mov    dword ptr [esp + 8], eax
0772C5  call   0x58850
0772CA  mov    dword ptr [esp], 1
0772D1  mov    esi, 1
0772D6  call   0x15c8c
0772DB  mov    dword ptr [ebx + 0xe0], eax
0772E1  test   eax, eax
0772E3  jne    0x772f4
0772E5  mov    dword ptr [ebx + 0xe0], 0xffffffff
0772EF  mov    eax, 0xffffffff
0772F4  shl    eax, 4
0772F7  mov    dword ptr [ebx + 0xe0], eax
0772FD  mov    dword ptr [esp], esi
077300  call   0x15c8c
077305  mov    dword ptr [ebx + 0xe4], eax
07730B  test   eax, eax
07730D  jne    0x7731e
07730F  mov    dword ptr [ebx + 0xe4], 0xffffffff
077319  mov    eax, 0xffffffff
07731E  shl    eax, 4
077321  mov    dword ptr [ebx + 0xe4], eax
077327  mov    dword ptr [esp], esi
07732A  call   0x15c8c
07732F  mov    dword ptr [ebx + 0xe8], eax
077335  test   eax, eax
077337  jne    0x77348
077339  mov    dword ptr [ebx + 0xe8], 0xffffffff
077343  mov    eax, 0xffffffff
077348  shl    eax, 4
07734B  mov    dword ptr [ebx + 0xe8], eax
077351  mov    dword ptr [esp], esi
077354  call   0x15c8c
077359  lea    eax, [eax + eax*4]
07735C  shl    eax, 1
07735E  mov    dword ptr [ebx + 0xec], eax
077364  mov    dword ptr [esp], edi
077367  lea    esi, [0xaff78]
07736D  mov    dword ptr [esp + 4], 0xaff78
077375  call   0x3da60
07737A  test   al, al
07737C  je     0x773c8
07737E  mov    dword ptr [esp], edi
077381  mov    dword ptr [esp + 4], esi
077385  call   0x3db6c
07738A  and    eax, 0xff
07738F  shl    eax, 8
077392  mov    dword ptr [ebp - 4], eax
077395  mov    dword ptr [esp], edi
077398  mov    dword ptr [esp + 4], esi
07739C  call   0x3db10
0773A1  and    eax, 0xff
0773A6  shl    eax, 8
0773A9  mov    dword ptr [ebp - 8], eax
0773AC  mov    dword ptr [0xbee14], eax
0773B1  mov    dword ptr [esp], eax
0773B4  mov    eax, dword ptr [ebp - 4]
0773B7  mov    dword ptr [esp + 4], eax
0773BB  call   0x15d98
0773C0  lea    eax, [eax + eax*8]
0773C3  mov    dword ptr [0xbee14], eax
0773C8  mov    dword ptr [esp], edi
0773CB  mov    dword ptr [esp + 4], 0xaff80
0773D3  call   0x3da60
0773D8  test   al, al
0773DA  je     0x7742a
0773DC  add    dword ptr [0xbee14], 0x900
0773E6  mov    eax, dword ptr [0xbd9c0]
0773EB  cmp    dword ptr [ebx], eax
0773ED  jne    0x7742a
0773EF  cmp    byte ptr [0xafffd], 0
0773F6  jne    0x7742a
0773F8  cmp    byte ptr [0xaf52a], 0
0773FF  jne    0x7742a
077401  mov    dword ptr [ebp - 4], 0x200
077408  mov    dword ptr [esp], 0xbce38
07740F  mov    dword ptr [esp + 4], 0xbb1d8
077417  mov    eax, dword ptr [ebp - 4]
07741A  mov    dword ptr [esp + 8], eax
07741E  call   0x58850
077423  mov    byte ptr [0xafffd], 1
07742A  mov    dword ptr [esp], edi
07742D  lea    esi, [0xaff98]
077433  mov    dword ptr [esp + 4], 0xaff98
07743B  call   0x3da60
077440  test   al, al
077442  je     0x77490
077444  mov    dword ptr [esp], edi
077447  mov    dword ptr [esp + 4], esi
07744B  call   0x3db6c
077450  and    eax, 0xff
077455  shl    eax, 8
077458  mov    dword ptr [ebp - 4], eax
07745B  mov    dword ptr [esp], edi
07745E  mov    dword ptr [esp + 4], esi
077462  call   0x3db10
077467  and    eax, 0xff
07746C  shl    eax, 8
07746F  mov    dword ptr [ebp - 8], eax
077472  mov    edx, dword ptr [ebp - 4]
077475  mov    ecx, edx
077477  sub    ecx, eax
077479  mov    dword ptr [0xbee1c], ecx
07747F  mov    dword ptr [esp], ecx
077482  mov    dword ptr [esp + 4], edx
077486  call   0x15d98
07748B  mov    dword ptr [0xbee1c], eax
077490  mov    dword ptr [esp], edi
077493  lea    esi, [0xaffa0]
077499  mov    dword ptr [esp + 4], 0xaffa0
0774A1  call   0x3da60
0774A6  test   al, al
0774A8  je     0x774f6
0774AA  mov    dword ptr [esp], edi
0774AD  mov    dword ptr [esp + 4], esi
0774B1  call   0x3db6c
0774B6  and    eax, 0xff
0774BB  shl    eax, 8
0774BE  mov    dword ptr [ebp - 4], eax
0774C1  mov    dword ptr [esp], edi
0774C4  mov    dword ptr [esp + 4], esi
0774C8  call   0x3db10
0774CD  and    eax, 0xff
0774D2  shl    eax, 8
0774D5  mov    dword ptr [ebp - 8], eax
0774D8  mov    edx, dword ptr [ebp - 4]
0774DB  mov    ecx, edx
0774DD  sub    ecx, eax
0774DF  mov    dword ptr [0xbee20], ecx
0774E5  mov    dword ptr [esp], ecx
0774E8  mov    dword ptr [esp + 4], edx
0774EC  call   0x15d98
0774F1  mov    dword ptr [0xbee20], eax
0774F6  mov    dword ptr [esp], edi
0774F9  lea    esi, [0xaffb0]
0774FF  mov    dword ptr [esp + 4], 0xaffb0
077507  call   0x3da60
07750C  test   al, al
07750E  je     0x7755c
077510  mov    dword ptr [esp], edi
077513  mov    dword ptr [esp + 4], esi
077517  call   0x3db6c
07751C  and    eax, 0xff
077521  shl    eax, 8
077524  mov    dword ptr [ebp - 4], eax
077527  mov    dword ptr [esp], edi
07752A  mov    dword ptr [esp + 4], esi
07752E  call   0x3db10
077533  and    eax, 0xff
077538  shl    eax, 8
07753B  mov    dword ptr [ebp - 8], eax
07753E  mov    edx, dword ptr [ebp - 4]
077541  mov    ecx, edx
077543  sub    ecx, eax
077545  mov    dword ptr [0xbee24], ecx
07754B  mov    dword ptr [esp], ecx
07754E  mov    dword ptr [esp + 4], edx
077552  call   0x15d98
077557  mov    dword ptr [0xbee24], eax
07755C  mov    dword ptr [esp], edi
07755F  mov    dword ptr [esp + 4], 0xaffb8
077567  call   0x3da60
07756C  lea    esi, [0xaffc0]
077572  test   al, al
077574  jne    0x7759e
077576  mov    dword ptr [esp], edi
077579  mov    dword ptr [esp + 4], 0xaffc8
077581  call   0x3da60
077586  test   al, al
077588  jne    0x7759e
07758A  mov    dword ptr [esp], edi
07758D  mov    dword ptr [esp + 4], esi
077591  call   0x3da60
077596  test   al, al
077598  je     0x77678
07759E  mov    dword ptr [esp], edi
0775A1  mov    dword ptr [esp + 4], 0xaffb8
0775A9  call   0x3db6c
0775AE  and    eax, 0xff
0775B3  shl    eax, 8
0775B6  mov    dword ptr [ebp - 4], eax
0775B9  mov    dword ptr [esp], edi
0775BC  mov    dword ptr [esp + 4], esi
0775C0  call   0x3db6c
0775C5  and    eax, 0xff
0775CA  shl    eax, 8
0775CD  add    dword ptr [ebp - 4], eax
0775D0  mov    dword ptr [esp], edi
0775D3  mov    dword ptr [esp + 4], 0xaffc8
0775DB  call   0x3db6c
0775E0  and    eax, 0xff
0775E5  shl    eax, 8
0775E8  add    dword ptr [ebp - 4], eax
0775EB  mov    dword ptr [esp], edi
0775EE  mov    dword ptr [esp + 4], 0xaffb8
0775F6  call   0x3db10
0775FB  and    eax, 0xff
077600  shl    eax, 8
077603  mov    dword ptr [ebp - 8], eax
077606  mov    dword ptr [esp], edi
077609  mov    dword ptr [esp + 4], esi
07760D  call   0x3db10
077612  and    eax, 0xff
077617  shl    eax, 8
07761A  add    dword ptr [ebp - 8], eax
07761D  mov    dword ptr [esp], edi
077620  mov    dword ptr [esp + 4], 0xaffc8
077628  call   0x3db10
07762D  and    eax, 0xff
077632  shl    eax, 8
077635  add    eax, dword ptr [ebp - 8]
077638  mov    dword ptr [ebp - 8], eax
07763B  mov    edx, dword ptr [ebp - 4]
07763E  mov    ecx, edx
077640  sub    ecx, eax
077642  mov    dword ptr [0xbee28], ecx
077648  mov    dword ptr [esp], ecx
07764B  mov    dword ptr [esp + 4], edx
07764F  call   0x15d98
077654  mov    dword ptr [0xbee28], eax
077659  mov    eax, dword ptr [0xbee28]
07765E  lea    ecx, [eax + eax]
077661  add    eax, ecx
077663  sar    eax, 2
077666  add    eax, 0x40
077669  mov    dword ptr [0xbee28], eax
07766E  mov    eax, dword ptr [0xbee28]
077673  mov    dword ptr [0xbee2c], eax
077678  mov    dword ptr [esp], edi
07767B  mov    dword ptr [esp + 4], 0xaff90
077683  call   0x3dab8
077688  test   al, al
07768A  je     0x776d6
07768C  inc    dword ptr [0xbee18]
077692  mov    eax, dword ptr [0xbd9c0]
077697  cmp    dword ptr [ebx], eax
077699  jne    0x776d6
07769B  cmp    byte ptr [0xaf52e], 0
0776A2  jne    0x776d6
0776A4  cmp    byte ptr [0xaf52a], 0
0776AB  jne    0x776d6
0776AD  mov    dword ptr [ebp - 4], 0x200
0776B4  mov    dword ptr [esp], 0xbce38
0776BB  mov    dword ptr [esp + 4], 0xbb1e8
0776C3  mov    eax, dword ptr [ebp - 4]
0776C6  mov    dword ptr [esp + 8], eax
0776CA  call   0x58850
0776CF  mov    byte ptr [0xaf52e], 1
0776D6  mov    dword ptr [esp], edi
0776D9  lea    esi, [0xaffd0]
0776DF  mov    dword ptr [esp + 4], 0xaffd0
0776E7  call   0x3da60
0776EC  test   al, al
0776EE  je     0x777f8
0776F4  mov    dword ptr [esp], edi
0776F7  mov    dword ptr [esp + 4], esi
0776FB  call   0x3db6c
077700  and    eax, 0xff
077705  shl    eax, 8
077708  mov    dword ptr [ebp - 4], eax
07770B  mov    dword ptr [esp], edi
07770E  mov    dword ptr [esp + 4], esi
077712  call   0x3db10
077717  and    eax, 0xff
07771C  shl    eax, 8
07771F  mov    dword ptr [ebp - 8], eax
077722  mov    dword ptr [0xbee30], eax
077727  mov    dword ptr [esp], eax
07772A  mov    eax, dword ptr [ebp - 4]
07772D  mov    dword ptr [esp + 4], eax
077731  call   0x15d98
077736  mov    dword ptr [0xbee30], eax
07773B  cmp    dword ptr [0xbee30], 0x40
077742  jle    0x777ad
077744  mov    dword ptr [ebp - 0xc], 1
07774B  mov    ecx, dword ptr [ebp - 0xc]
07774E  mov    dword ptr [esp], ecx
077751  mov    dword ptr [esp + 4], eax
077755  call   0x15dab
07775A  lea    eax, [eax + eax*4]
07775D  shl    eax, 1
07775F  add    dword ptr [0xbee18], eax
077765  mov    dword ptr [ebp - 0xc], eax
077768  mov    eax, dword ptr [ebx]
07776A  cmp    eax, dword ptr [0xbd9c0]
077770  jne    0x777af
077772  cmp    byte ptr [0xaf52e], 0
077779  jne    0x777af
07777B  cmp    byte ptr [0xaf52a], 0
077782  jne    0x777af
077784  mov    dword ptr [ebp - 0x10], 0x200
07778B  mov    dword ptr [esp], 0xbce38
077792  mov    dword ptr [esp + 4], 0xbb1f8
07779A  mov    eax, dword ptr [ebp - 0x10]
07779D  mov    dword ptr [esp + 8], eax
0777A1  call   0x58850
0777A6  mov    byte ptr [0xaf52e], 1
0777AD  mov    eax, dword ptr [ebx]
0777AF  mov    ecx, dword ptr [ebp - 4]
0777B2  cmp    dword ptr [ebp - 8], ecx
0777B5  jl     0x777c8
0777B7  mov    dword ptr [0xbee30], 0
0777C1  mov    ecx, eax
0777C3  jmp    0x777fa
0777C5  nop    
0777C6  nop    
0777C7  nop    
0777C8  mov    ecx, 0x100
0777CD  sub    ecx, dword ptr [0xbee30]
0777D3  mov    dword ptr [0xbee30], ecx
0777D9  mov    ecx, dword ptr [0xbee30]
0777DF  lea    ecx, [ecx + ecx*2]
0777E2  sar    ecx, 2
0777E5  mov    dword ptr [0xbee30], ecx
0777EB  mov    ecx, eax
0777ED  add    dword ptr [0xbee30], 0x40
0777F4  jmp    0x777fa
0777F6  nop    
0777F7  nop    
0777F8  mov    ecx, dword ptr [ebx]
0777FA  cmp    dword ptr [0xbd9c0], ecx
077800  jne    0x77872
077802  mov    eax, dword ptr [0xaffec]
077807  test   eax, eax
077809  je     0x77849
07780B  mov    edx, dword ptr [0xafff0]
077811  sub    edx, dword ptr [0xaeae0]
077817  mov    dword ptr [0xafff0], edx
07781D  cmp    dword ptr [0xafff0], 0
077824  jg     0x77849
077826  mov    edx, 0x100
07782B  inc    eax
07782C  mov    dword ptr [ebp - 4], edx
07782F  mov    dword ptr [0xafff0], edx
077835  mov    dword ptr [0xaffec], eax
07783A  cmp    eax, 8
07783D  jle    0x77849
07783F  mov    dword ptr [0xaffec], 0
077849  cmp    dword ptr [0xbfeb4], 0x20
077850  jne    0x77872
077852  test   byte ptr [0xbfeb8], 0xc
077859  jne    0x77872
07785B  mov    dword ptr [0xaffec], 1
077865  mov    eax, 0x100
07786A  mov    dword ptr [ebp - 4], eax
07786D  mov    dword ptr [0xafff0], eax
077872  cmp    dword ptr [0xbd9c0], ecx
077878  jne    0x77c6e
07787E  mov    eax, dword ptr [0xaffec]
077883  test   eax, eax
077885  je     0x77c6e
07788B  cmp    dword ptr [0xafff0], 0x100
077895  sete   cl
077898  shl    ecx, 0x18
07789B  sar    ecx, 0x18
07789E  test   cl, cl
0778A0  je     0x77c6e
0778A6  lea    ecx, [eax - 1]
0778A9  cmp    ecx, 7
0778AC  ja     0x77c6e
0778B2  lea    esi, [0xbce38]
0778B8  jmp    dword ptr cs:[ecx*4 + 0x778c0]
0778C0  loopne 0x7793a
0778C2  pop    es
0778C3  add    byte ptr [eax + 0x79], dl
0778C6  pop    es
0778C7  add    byte ptr [esi - 0x35fff887], bl
0778CD  jns    0x778d6
0778CF  add    byte ptr [eax + 0x7a], dl
0778D2  pop    es
0778D3  add    al, ah
0778D5  jp     0x778de
0778D7  add    byte ptr [eax + 0x7b], ch
0778DA  pop    es
0778DB  add    al, dh
0778DD  jnp    0x778e6
0778DF  add    byte ptr [eax + 0xdcbb], al
0778E5  add    byte ptr [eax], al
0778E7  je     0x77904
0778E9  mov    dword ptr [ebp - 4], 0x100
0778F0  mov    dword ptr [esp], esi
0778F3  mov    dword ptr [esp + 4], 0xbb20c
0778FB  mov    eax, dword ptr [ebp - 4]
0778FE  jmp    0x77c65
077903  nop    
077904  mov    dword ptr [esp], edi
077907  mov    dword ptr [esp + 4], 0xaffe4
07790F  call   0x3da60
077914  test   al, al
077916  je     0x77934
077918  mov    dword ptr [ebp - 4], 0x100
07791F  mov    dword ptr [esp], esi
077922  mov    dword ptr [esp + 4], 0xbb21c
07792A  mov    eax, dword ptr [ebp - 4]
07792D  jmp    0x77c65
077932  nop    
077933  nop    
077934  mov    dword ptr [ebp - 4], 0x100
07793B  mov    dword ptr [esp], esi
07793E  mov    dword ptr [esp + 4], 0xbb22c
077946  mov    eax, dword ptr [ebp - 4]
077949  jmp    0x77c65
07794E  nop    
07794F  nop    
077950  cmp    dword ptr [ebx + 0xf4], 0
077957  jg     0x77974
077959  mov    dword ptr [ebp - 4], 0x100
077960  mov    dword ptr [esp], esi
077963  mov    dword ptr [esp + 4], 0xbb238
07796B  mov    eax, dword ptr [ebp - 4]
07796E  jmp    0x77c65
077973  nop    
077974  cmp    dword ptr [0xbee14], 0
07797B  je     0x77998
07797D  mov    dword ptr [ebp - 4], 0x100
077984  mov    dword ptr [esp], esi
077987  mov    dword ptr [esp + 4], 0xbb244
07798F  mov    eax, dword ptr [ebp - 4]
077992  jmp    0x77c65
077997  nop    
077998  inc    eax
077999  mov    dword ptr [0xaffec], eax
07799E  cmp    dword ptr [0xbee18], 0
0779A5  je     0x779c4
0779A7  mov    dword ptr [ebp - 4], 0x100
0779AE  mov    dword ptr [esp], esi
0779B1  mov    dword ptr [esp + 4], 0xbb254
0779B9  mov    eax, dword ptr [ebp - 4]
0779BC  jmp    0x77c65
0779C1  nop    
0779C2  nop    
0779C3  nop    
0779C4  inc    eax
0779C5  mov    dword ptr [0xaffec], eax
0779CA  mov    eax, dword ptr [0xbee30]
0779CF  cmp    eax, 0x100
0779D4  jne    0x779f0
0779D6  mov    dword ptr [ebp - 4], 0x100
0779DD  mov    dword ptr [esp], esi
0779E0  mov    dword ptr [esp + 4], 0xbb260
0779E8  mov    eax, dword ptr [ebp - 4]
0779EB  jmp    0x77c65
0779F0  test   eax, eax
0779F2  jne    0x77a10
0779F4  mov    dword ptr [ebp - 4], 0x100
0779FB  mov    dword ptr [esp], esi
0779FE  mov    dword ptr [esp + 4], 0xbb26c
077A06  mov    eax, dword ptr [ebp - 4]
077A09  jmp    0x77c65
077A0E  nop    
077A0F  nop    
077A10  cmp    eax, 0x80
077A15  jge    0x77a34
077A17  mov    dword ptr [ebp - 4], 0x100
077A1E  mov    dword ptr [esp], esi
077A21  mov    dword ptr [esp + 4], 0xbb278
077A29  mov    eax, dword ptr [ebp - 4]
077A2C  jmp    0x77c65
077A31  nop    
077A32  nop    
077A33  nop    
077A34  mov    dword ptr [ebp - 4], 0x100
077A3B  mov    dword ptr [esp], esi
077A3E  mov    dword ptr [esp + 4], 0xbb290
077A46  mov    eax, dword ptr [ebp - 4]
077A49  jmp    0x77c65
077A4E  nop    
077A4F  nop    
077A50  mov    eax, dword ptr [0xbee28]
077A55  cmp    eax, 0x100
077A5A  jne    0x77a78
077A5C  mov    dword ptr [ebp - 4], 0x100
077A63  mov    dword ptr [esp], esi
077A66  mov    dword ptr [esp + 4], 0xbb2a0
077A6E  mov    eax, dword ptr [ebp - 4]
077A71  jmp    0x77c65
077A76  nop    
077A77  nop    
077A78  test   eax, eax
077A7A  jle    0x77a85
077A7C  test   byte ptr [ebx + 0x104], 0x10
077A83  je     0x77aa0
077A85  mov    dword ptr [ebp - 4], 0x100
077A8C  mov    dword ptr [esp], esi
077A8F  mov    dword ptr [esp + 4], 0xbb2ac
077A97  mov    eax, dword ptr [ebp - 4]
077A9A  jmp    0x77c65
077A9F  nop    
077AA0  cmp    eax, 0x80
077AA5  jg     0x77ac4
077AA7  mov    dword ptr [ebp - 4], 0x100
077AAE  mov    dword ptr [esp], esi
077AB1  mov    dword ptr [esp + 4], 0xbb2bc
077AB9  mov    eax, dword ptr [ebp - 4]
077ABC  jmp    0x77c65
077AC1  nop    
077AC2  nop    
077AC3  nop    
077AC4  mov    dword ptr [ebp - 4], 0x100
077ACB  mov    dword ptr [esp], esi
077ACE  mov    dword ptr [esp + 4], 0xbb2d4
077AD6  mov    eax, dword ptr [ebp - 4]
077AD9  jmp    0x77c65
077ADE  nop    
077ADF  nop    
077AE0  mov    eax, dword ptr [0xbee24]
077AE5  cmp    eax, 0x100
077AEA  jne    0x77b08
077AEC  mov    dword ptr [ebp - 4], 0x100
077AF3  mov    dword ptr [esp], esi
077AF6  mov    dword ptr [esp + 4], 0xbb2e4
077AFE  mov    eax, dword ptr [ebp - 4]
077B01  jmp    0x77c65
077B06  nop    
077B07  nop    
077B08  test   eax, eax
077B0A  jne    0x77b28
077B0C  mov    dword ptr [ebp - 4], 0x100
077B13  mov    dword ptr [esp], esi
077B16  mov    dword ptr [esp + 4], 0xbb2f0
077B1E  mov    eax, dword ptr [ebp - 4]
077B21  jmp    0x77c65
077B26  nop    
077B27  nop    
077B28  cmp    eax, 0x80
077B2D  jge    0x77b4c
077B2F  mov    dword ptr [ebp - 4], 0x100
077B36  mov    dword ptr [esp], esi
077B39  mov    dword ptr [esp + 4], 0xbb304
077B41  mov    eax, dword ptr [ebp - 4]
077B44  jmp    0x77c65
077B49  nop    
077B4A  nop    
077B4B  nop    
077B4C  mov    dword ptr [ebp - 4], 0x100
077B53  mov    dword ptr [esp], esi
077B56  mov    dword ptr [esp + 4], 0xbb320
077B5E  mov    eax, dword ptr [ebp - 4]
077B61  jmp    0x77c65
077B66  nop    
077B67  nop    
077B68  mov    eax, dword ptr [0xbee1c]
077B6D  cmp    eax, 0x100
077B72  jne    0x77b90
077B74  mov    dword ptr [ebp - 4], 0x100
077B7B  mov    dword ptr [esp], esi
077B7E  mov    dword ptr [esp + 4], 0xbb330
077B86  mov    eax, dword ptr [ebp - 4]
077B89  jmp    0x77c65
077B8E  nop    
077B8F  nop    
077B90  test   eax, eax
077B92  jne    0x77bb0
077B94  mov    dword ptr [ebp - 4], 0x100
077B9B  mov    dword ptr [esp], esi
077B9E  mov    dword ptr [esp + 4], 0xbb33c
077BA6  mov    eax, dword ptr [ebp - 4]
077BA9  jmp    0x77c65
077BAE  nop    
077BAF  nop    
077BB0  cmp    eax, 0x80
077BB5  jge    0x77bd4
077BB7  mov    dword ptr [ebp - 4], 0x100
077BBE  mov    dword ptr [esp], esi
077BC1  mov    dword ptr [esp + 4], 0xbb350
077BC9  mov    eax, dword ptr [ebp - 4]
077BCC  jmp    0x77c65
077BD1  nop    
077BD2  nop    
077BD3  nop    
077BD4  mov    dword ptr [ebp - 4], 0x100
077BDB  mov    dword ptr [esp], esi
077BDE  mov    dword ptr [esp + 4], 0xbb368
077BE6  mov    eax, dword ptr [ebp - 4]
077BE9  jmp    0x77c65
077BEE  nop    
077BEF  nop    
077BF0  mov    eax, dword ptr [0xbee20]
077BF5  cmp    eax, 0x100
077BFA  jne    0x77c14
077BFC  mov    dword ptr [ebp - 4], 0x100
077C03  mov    dword ptr [esp], esi
077C06  mov    dword ptr [esp + 4], 0xbb378
077C0E  mov    eax, dword ptr [ebp - 4]
077C11  jmp    0x77c65
077C13  nop    
077C14  test   eax, eax
077C16  jne    0x77c30
077C18  mov    dword ptr [ebp - 4], 0x100
077C1F  mov    dword ptr [esp], esi
077C22  mov    dword ptr [esp + 4], 0xbb384
077C2A  mov    eax, dword ptr [ebp - 4]
077C2D  jmp    0x77c65
077C2F  nop    
077C30  cmp    eax, 0x80
077C35  jge    0x77c50
077C37  mov    dword ptr [ebp - 4], 0x100
077C3E  mov    dword ptr [esp], esi
077C41  mov    dword ptr [esp + 4], 0xbb398
077C49  mov    eax, dword ptr [ebp - 4]
077C4C  jmp    0x77c65
077C4E  nop    
077C4F  nop    
077C50  mov    dword ptr [ebp - 4], 0x100
077C57  mov    dword ptr [esp], esi
077C5A  mov    dword ptr [esp + 4], 0xbb3b4
077C62  mov    eax, dword ptr [ebp - 4]
077C65  mov    dword ptr [esp + 8], eax
077C69  call   0x58850
077C6E  mov    ebx, dword ptr [ebp - 0x20]
077C71  mov    esi, dword ptr [ebp - 0x1c]
077C74  mov    edi, dword ptr [ebp - 0x18]
077C77  mov    esp, ebp
077C79  pop    ebp
077C7A  ret    
077C7B  nop    
077C7C  ret    
