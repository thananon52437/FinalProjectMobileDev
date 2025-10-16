/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  const collection = app.findCollectionByNameOrId("pbc_4092854851")

  // add field
  collection.fields.addAt(4, new Field({
    "hidden": false,
    "id": "select4037694829",
    "maxSelect": 1,
    "name": "category_Other",
    "presentable": false,
    "required": true,
    "system": false,
    "type": "select",
    "values": [
      "Electronics",
      "Clothing",
      "Food",
      "Books",
      "Other"
    ]
  }))

  // add field
  collection.fields.addAt(5, new Field({
    "hidden": false,
    "id": "bool29575198",
    "name": "in_stock",
    "presentable": false,
    "required": false,
    "system": false,
    "type": "bool"
  }))

  // add field
  collection.fields.addAt(6, new Field({
    "autogeneratePattern": "",
    "hidden": false,
    "id": "text2895943165",
    "max": 500,
    "min": 0,
    "name": "image_url",
    "pattern": "",
    "presentable": false,
    "primaryKey": false,
    "required": false,
    "system": false,
    "type": "text"
  }))

  return app.save(collection)
}, (app) => {
  const collection = app.findCollectionByNameOrId("pbc_4092854851")

  // remove field
  collection.fields.removeById("select4037694829")

  // remove field
  collection.fields.removeById("bool29575198")

  // remove field
  collection.fields.removeById("text2895943165")

  return app.save(collection)
})
