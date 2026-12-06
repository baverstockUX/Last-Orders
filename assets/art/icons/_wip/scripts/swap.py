"""Replace a numbered icon block ('# NN. ...' up to the next numbered block,
the '# Weapons' helper or the end of the file) in a spec file.
Usage: swap.py spec_file NN new_block_file"""
import sys, re
def swap(path, num, text):
    lines = open(path).read().split("\n")
    start = next(i for i, l in enumerate(lines) if l.startswith("# %d. " % num))
    end = len(lines)
    for i in range(start + 1, len(lines)):
        if re.match(r"# \d+\. ", lines[i]) or lines[i].startswith("# Weapons"):
            end = i; break
    new = text.rstrip("\n").split("\n") + [""]
    lines[start:end] = new
    open(path, "w").write("\n".join(lines))
if __name__ == "__main__":
    swap(sys.argv[1], int(sys.argv[2]), open(sys.argv[3]).read())
