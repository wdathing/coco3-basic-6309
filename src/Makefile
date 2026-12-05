# The enhanced CoCo 3 ROM: a 32K image for $8000-$FFFF.
#
# Sources are single-version copies of the originals in the top directory
# (Color BASIC 2.0, Extended BASIC 2.0, Super Extended BASIC 2.0), assembled
# together by coco3.asm.  The originals stay untouched as the stock reference.

AS = lwasm --6309 --format=raw --pragma=noindex0tonone
SRC = coco3.asm cocodefs.asm ecb.asm cb.asm secb.asm

all: coco3-6309.rom coco3-6309p.rom

coco3-6309.rom: $(SRC)
	$(AS) -o $@ -l$(@:.rom=.lst) coco3.asm -DCOCOPAL=0

coco3-6309p.rom: $(SRC)
	$(AS) -o $@ -l$(@:.rom=.lst) coco3.asm -DCOCOPAL=1

# Same as the stock ROM?  True until the first change to the code.
stock-check: all
	@sha1sum coco3-6309.rom | grep -q e0d82953fb6fd03768604933df1ce8bc51fc427d && echo "NTSC: same as stock" || echo "NTSC: differs from stock"
	@sha1sum coco3-6309p.rom | grep -q 631e383068b1f52a8f419f4114b69501b21cf379 && echo "PAL: same as stock" || echo "PAL: differs from stock"

clean:
	rm -f *.rom *.lst

.PHONY: all clean stock-check
