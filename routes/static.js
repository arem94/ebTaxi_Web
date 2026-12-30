const express = require("express");
const router = express.Router();
const path = require("path");
const fs = require('fs');
const formidable = require('formidable');

// تابعی برای ایجاد پوشه‌ها به صورت بازگشتی
function ensureDirectoryExistence(filePath) {
  const dirname = path.dirname(filePath + '/as');
  if (fs.existsSync(dirname)) {
    return true;
  }
  fs.mkdirSync(dirname, { recursive: true });
}


function saveFile(req, res, next) {
  try {
    var directory = req.params[0];


    filePath = './public/files' + (!directory ? "" : "/" + directory);
    var uploadDir = path.resolve(filePath);
    ensureDirectoryExistence(filePath);

    const form = formidable({
      multiples: true,
      keepExtensions: true,
      maxFileSize: 10 * 1024 * 1024, // حداکثر حجم فایل: 10MB
      hash: false,
      uploadDir: uploadDir
    });

    form.parse(req, (err, fields, files) => {
      if (err) {

        return res.status(500).send('Error parsing the files');
      }

      const oldPath = files?.file?.filepath;
      const newPath = path.join(uploadDir, files?.file?.originalFilename);

      fs.rename(oldPath, newPath, (err) => {
        if (err) {
          return res.status(500).send('Error saving the file' + err);
        }

        res.send({
          message: 'File uploaded successfully',
          file: {
            originalFilename: files.file.originalFilename,
            newFilename: path.basename(newPath),
            size: files.file.size,
            type: files.file.mimetype
          }
        });
      });
    });
  } catch (e) {

  }
}

router.post('/files/{*splat}', saveFile);
router.post('/files', saveFile);



router.get("/files/{*splat}", (req, res) => {
      console.log("ssssssssssssss", req.params?.splat)

  res.sendFile(path.resolve("./public/files/" + req.params?.splat));
});


router.use("/rules", (req, res) => {
  res.sendFile(path.resolve("./public/site/rules.html"));
});

router.use("/customer-privacy", (req, res) => {
  res.sendFile(path.resolve("./public/site/customr-privacy-policy.html"));
});

router.use("/static/{*splat}", (req, res) => {
  res.sendFile(path.resolve("./public/" + req.params?.splat));
});

router.use("/", (req, res) => {
  res.status(404).sendFile(path.resolve("./public/site/not-find.html"));
});

module.exports = router;
