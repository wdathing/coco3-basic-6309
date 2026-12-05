import sys
d=open(sys.argv[1],'rb').read()
i=d.rfind(b'RSLT')
if i<0: print('marker not found'); sys.exit(1)
j=d.find(b'/',i)
v=[int(x) for x in d[i+4:j].split()]
names=['slow','fast','turbo','fast again','slow+$5A']
print('ticks: '+'  '.join(f'{n}={x}' for n,x in zip(names,v)))
print('speed: '+'  '.join(f'{n}={v[0]/x:.2f}x' for n,x in zip(names,v) if x))
