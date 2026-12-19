require "digest"
require "zlib"
require "fileutils"

def inicio_do_repositorio
       if Dir.exist?(".rgit")
    puts "Already a git repository"
    else
        Dir.mkdir(".rgit")
        Dir.mkdir(".rgit/objects")
        File.write(".rgit/HEAD", "ref: refs/heads/main\n")
        puts "Git repository initialized"
    end
end
def arquivo_hash(arquivo)
            conteudo =  File.binread(arquivo)
        objeto = "blob #{conteudo.bytesize}\0#{conteudo}"
        hash = Digest::SHA1.hexdigest(objeto)

        pasta = ".rgit/objects/#{hash[0, 2]}"
        caminho = "#{pasta}/#{hash[2..]}"
        FileUtils.mkdir_p(pasta)
        File.binwrite(caminho, Zlib::Deflate.deflate(objeto))
        puts hash
end
def cat_file(hash)
        caminho = ".rgit/objects/#{hash[0, 2]}/#{hash[2..]}"
         objeto = Zlib::Inflate.inflate(File.binread(caminho))
         puts objeto.split("\0", 2)[1]
end

comando = ARGV[0]
if comando == "init"
    inicio_do_repositorio
    
    elsif comando == "hash-object"
        arquivo = ARGV[1]
        arquivo_hash(arquivo)

    elsif comando == "cat-file"
        hash = ARGV[1]
        cat_file(hash)
end